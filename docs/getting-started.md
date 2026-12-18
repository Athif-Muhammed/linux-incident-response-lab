# Operator guide

Use Ubuntu Server 24.04 or a VM. Allow about 4 GiB for the guest and space for images. Both services have a 64 MiB container memory limit and 0.5 CPU quota each. Docker and the host consume additional resources.

Use Bash 5, a current local Linux Docker Engine with Compose v2, curl, coreutils, grep, awk, iproute2, util-linux, procps and Python 3. Make is optional. Native tests also need an installed Nginx binary. ShellCheck and shfmt enable lint and formatting checks. Nothing installs automatically. Consult [Docker for Ubuntu](https://docs.docker.com/engine/install/ubuntu/) before authorizing host changes. On WSL start Docker Desktop and enable integration for the chosen distro if permitted, or use a separate Ubuntu VM.

```bash
docker version
docker compose version
docker context inspect --format '{{.Endpoints.docker.Host}}'
docker ps -a
docker network ls
docker volume ls
ip -br addr
ss -ltnp 'sport = :8080'
docker compose config -q
bash scripts/setup.sh
bash scripts/start.sh
bash scripts/status.sh
```

Reserve project `athif-ir-lab` and bridge `athif-ir-lab_lab` for this checkout. Use a Unix socket with DOCKER_CONTEXT unset. Stop on any name or port collision. The first start may download images. Scripts use a fixed Compose file and refuse foreign working directories. Start preserves existing containers. If settings change, review and remove only your own lab via confirmed cleanup before a fresh start.

## Configuration and operations

Optionally `cp -n .env.example .env` before starting. Use one decimal KEY=value per line, no quotes or inline comments. Exported variables override file values. LAB_PORT accepts 1024–65535. Backend debugging stays inside the bridge via `docker compose exec -T proxy wget -qO- http://backend/`. No binding on 8081 is needed.

| Make | Bash |
|---|---|
| setup, start, status, stop, diagnose | `bash scripts/<target>.sh` |
| health | `bash scripts/health-check.sh --json` |
| evidence | `bash scripts/collect-evidence.sh` |
| test | `bash scripts/run-tests.sh` |
| cleanup CONFIRM=yes | `bash scripts/cleanup.sh --confirm` |

The direct Compose equivalents are `docker compose up -d --no-recreate`, `docker compose ps -a` and `docker compose stop`. The wrappers add ownership checks and polling. Never prune the daemon. Cleanup leaves images, captures and .lab state intact.

## Monitoring and recovery

TIMEOUT bounds curl in seconds. SLOW_MS, DISK_WARN (percent used on the checkout filesystem) and MEM_MIN (MiB available) generate warnings. Host thresholds are separate from container limits. Health and recovery JSON lines rotate at 256 KiB with one previous file. View with `tail -f .lab/health.jsonl`.

```bash
bash scripts/health-check.sh --json
bash scripts/recover.sh --dry-run
# Explicitly opt in for this invocation only
AUTO_RECOVER=1 bash scripts/recover.sh --auto
```

Each recovery call samples health. Three consecutive critical samples for the same single exited service are required by default. Two attempts per outage and a 120-second cooldown limit retries. A noncritical sample resets the budget. A running but unreachable service needs diagnosis. Dry-run records the decision and leaves service state unchanged. Exit 2 means critical or waiting. The monitor alone never repairs anything. Pause any scheduled repair before intentional stops or exercises.

Choose one optional scheduler. Review paths in [cron](../monitoring/cron/lab.cron) or [systemd](../monitoring/systemd/). The examples assume a checkout at ~/linux-incident-response-lab. To opt in manually, add the cron line using `crontab -e` or use these user units after checking for conflicting filenames.

```bash
mkdir -p ~/.config/systemd/user
cp -n monitoring/systemd/linux-ir.* ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now linux-ir.timer
systemctl --user list-timers
journalctl --user -u linux-ir.service -n 20
systemctl --user disable --now linux-ir.timer
```

Remove only the lab cron entry to stop cron monitoring. User timers depend on a running user manager. Neither scheduler is enabled by this repository.
