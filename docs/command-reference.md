# Ubuntu command reference

Use the project root. Replace ID with a lab container ID. File operations apply only to your own temporary sample. The inspection commands can reveal private information.

| Command | Example | Interpretation |
|---|---|---|
| docker | `docker version` | Compare client and server. A client alone cannot run containers. |
| docker compose | `docker compose ps -a` | Include exited services when tracing an outage. |
| docker inspect | `docker inspect -f '{{.State.Status}}' ID` | Query engine metadata without dumping environment variables. |
| docker logs | `docker logs --tail 20 ID` | Read recent stdout and stderr from one container. |
| docker network | `docker network inspect athif-ir-lab_lab` | Compare attached endpoints with expected services. |
| ss | `ss -ltnp` | List listening TCP sockets numerically with visible process owners. |
| ip | `ip -br addr` | Inspect link state and interface addresses in this namespace. |
| curl | `curl -i -m 5 http://127.0.0.1:8080/` | Bound the request and inspect headers plus body. |
| dig | `dig +short example.org` | Ask DNS directly if installed. Host DNS and container DNS differ. |
| getent | `docker compose exec -T proxy getent hosts backend` | Resolve through the proxy’s configured name services. |
| chmod | `chmod 600 sample` | Set owner read/write only on a disposable file. |
| chown | `chown "$(id -u):$(id -g)" sample` | Reassert your own identity on your fixture. Arbitrary changes require privilege. |
| stat | `stat -c '%U %G %a' sample` | Inspect owner, group and mode. |
| ps | `ps -eo pid,comm,%mem --sort=-%mem` | Find memory-heavy processes without exposing arguments. |
| free | `free -m` | Estimate reusable RAM from available memory. |
| df | `df -h .` | Read allocation counters for the containing filesystem. |
| du | `du -sh evidence` | Sum allocated blocks under a directory. |
| uptime | `uptime` | Compare load averages over 1, 5 and 15 minutes with CPU count. |
| systemctl | `systemctl --user status linux-ir.timer` | Inspect a user timer and its next trigger. |
| journalctl | `journalctl --user -u linux-ir.service -n 20` | Review recent oneshot output and exits. |
| crontab | `crontab -l` | Inspect the current user’s scheduled commands. |
| grep | `grep -F 'critical' .lab/health.jsonl` | Match literal text. Exit 1 means no matching lines. |
| nginx | `docker compose exec -T proxy nginx -t` | Parse configuration and test referenced files before reload. |
