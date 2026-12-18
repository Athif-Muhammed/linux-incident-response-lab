# Linux Infrastructure & Incident Response Lab

A terminal-based Ubuntu Server lab by [Athif Muhammed](https://github.com/Athif-Muhammed). Practice answering a support ticket when a web request fails, isolate the faulty layer and prove that the service has recovered. The lab uses Bash, Docker Compose, Nginx, BusyBox httpd, curl and Linux diagnostic tools. Python provides disposable test fixtures.

**Validation status** · Native Nginx returned **200 → 502 → 200** on Ubuntu WSL2. [UTC evidence](evidence/native.txt) shows all three access entries and an upstream connection refusal. The native test used a Python backend. Compose configuration and offline monitor tests passed. Docker runtime exercises and GitHub Actions remain pending.

```mermaid
flowchart LR
    C[Host curl] -->|127.0.0.1:8080| P
    subgraph B[Dedicated Docker bridge]
      P[Nginx proxy] -->|backend:80| A[BusyBox httpd]
      P -. lookup .-> D[Docker DNS]
    end
    M[Bash monitor] --> C
    M --> E[Local Docker engine]
    M --> L[Rotating JSON lines]
```

## Quick start

Use an ordinary user with access to a local Linux Docker engine and Compose v2. Read the [prerequisites and safety checks](docs/getting-started.md) first.

```bash
make setup
make start
curl -i http://127.0.0.1:8080/
make health
bash scripts/health-check.sh --json
```

A healthy request returns `linux-ir-lab backend OK`. The monitor checks that marker, status, elapsed time, container state, disk and available RAM. Exit codes are 0 healthy, 1 warning, 2 critical and 3 invalid setup or usage. Make maps recipe failures to its own status. Use Bash for exact codes.

## Practice tickets

| Exercise | Fault | Evidence status |
|---|---|---|
| [INC-001](incidents/INC-001-backend-failure/) | Backend service failure | Native analogue verified with Python upstream. Docker state inspection pending. |
| [INC-002](incidents/INC-002-nginx-configuration/) | Nginx configuration rejection | Native rejection and correction verified. Container reload pending. |
| [INC-003](incidents/INC-003-port-conflict/) | Loopback port conflict | Standalone socket exercise verified. Compose baseline pending. |
| [INC-004](incidents/INC-004-file-permissions/) | File access failure | Standalone permission denial and restored read verified. Compose baseline pending. |
| [INC-005](incidents/INC-005-networking-dns/) | Bridge connectivity failure | Pending Docker execution. |
| [INC-006](incidents/INC-006-resource-monitoring/) | Resource threshold warning | Warning transition verified with offline doubles. Live Docker statistics pending. |

## A troubleshooting session

Start with the user-visible symptom. Compare proxy errors to backend state before deciding what to restart.

```bash
bash scripts/simulate-incident.sh INC-001
curl -i http://127.0.0.1:8080/
docker compose ps -a
docker compose logs --tail 20 proxy
bash scripts/health-check.sh --json   # expect exit 2
bash scripts/recover.sh INC-001
make evidence
```

A refused upstream connection and a stopped backend support different conclusions than a running backend missing from the bridge. Check the service name from inside the proxy. Recheck the response body after restoring access.

## Testing and shutdown

```bash
bash scripts/run-tests.sh --static  # syntax, optional lint, offline tests
bash scripts/run-tests.sh --native  # local nginx, Python, no Docker needed
make test                           # inject all six faults in the lab
bash scripts/run-tests.sh INC-005    # repeat one exercise
make stop
make cleanup CONFIRM=yes            # optional removal of lab containers and bridge
```

Only the proxy publishes a loopback port. The containers run as numeric non-root users with read-only mounts, resource limits and dropped capabilities. Recovery is opt-in. [Security boundaries](SECURITY.md) matter because the host scripts use Docker access.

## Repository guide

- [Architecture](ARCHITECTURE.md), [delivery plan](IMPLEMENTATION.md) and [verification ledger](TASKS.md)
- [Compose](compose.yaml), [proxy](nginx/), [backend](backend/), [scripts](scripts/) and [monitoring](monitoring/)
- [Tests](tests/), [evidence policy](evidence/README.md) and [CI](.github/workflows/ci.yml)
- [Troubleshooting](docs/troubleshooting.md), [command reference](docs/command-reference.md) and [incident template](docs/incident-report-template.md)
- [Interview practice](docs/interview-preparation.md) and [portfolio checklist](docs/portfolio.md)

**Lessons and limits** · The native exercise showed that the proxy can keep serving HTTP while its upstream is down. Syntax validation catches a bad candidate before reload. The two services share one host, with no redundancy or TLS. The 4 GiB target has not been benchmarked. Timings from scripted loopback tests cannot predict human response time.
