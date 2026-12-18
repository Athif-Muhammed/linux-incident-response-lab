# Triage by layer

1. **Client** — Run `curl --noproxy '*' -i --max-time 5 http://127.0.0.1:8080/`. Curl 7 suggests a connection failure. Code 28 is a timeout. An HTTP error means an HTTP peer answered. Compare elapsed time to configured limits.
2. **Socket** — Check `ss -ltnp 'sport = :8080'` and `docker compose port proxy 8080`. Docker forwarding may use packet translation without a visible listener process. Select another LAB_PORT before first start if occupied.
3. **Gateway** — Run `docker compose exec -T proxy nginx -t` and `docker compose logs --tail 30 proxy`. A 502 may follow connection refusal or failed resolution. A slow upstream can yield 504. A client timeout may expire first.
4. **Discovery** — Inspect `docker network inspect athif-ir-lab_lab`. Compare endpoints to `docker compose ps -a`. Run getent and wget inside the proxy. The variable-based [proxy_pass](https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_pass) resolves through Docker DNS. Wait for the short cache to expire after reconnect.
5. **Process** — Use `docker inspect -f '{{.State.Status}} {{.State.OOMKilled}}' "$(docker compose ps -aq backend)"`. Compare an exit to resource counters before restarting. Loopback health alone misses disconnections.
6. **Host** — Compare `df -h .` and `du -sh .lab evidence`. If results differ, check mount boundaries and deleted open files. Use MemAvailable and per-container stats. Adjust lab thresholds only after recording a baseline.

## Common blockers

- Docker CLI reports WSL integration missing or no server section. Follow the [operator guide](getting-started.md). Do not restart system services for a lab check.
- A prior interruption left a failed endpoint. Inspect evidence and run the matching recovery script, then repeat one incident. For a project collision inspect Compose labels and working directory. Leave unfamiliar resources alone.
- A permission exercise succeeds unexpectedly. Verify you are an ordinary user on a Linux filesystem. The fixture uses /tmp because Windows mounts can ignore chmod.
- A healthy marker comes with a warning. Read the JSON thresholds before treating the sample as a service outage. Use `bash scripts/diagnose.sh` for a snapshot. Never paste its full output into a public ticket.
