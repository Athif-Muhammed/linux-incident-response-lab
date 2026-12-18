# Request path and failure boundaries

| Component | Purpose and mechanism | Diagnostic boundary |
|---|---|---|
| Compose | Declares a repeatable two-service project, bridge, read-only files and cgroup limits. | Compare rendered configuration with container inspect results. |
| Nginx | Accepts loopback traffic forwarded to port 8080, sets host and forwarding headers, then connects to the upstream. | Separate client status, gateway errors and TCP timeouts. |
| Bridge and DNS | Network namespaces isolate interfaces. Docker’s embedded resolver at 127.0.0.11 provides the backend alias. A variable upstream refreshes after a short cache lifetime. | Compare bridge membership, container-local resolution and direct HTTP. |
| BusyBox httpd | Serves a single immutable marker on port 80. Its local health check runs wget. | A loopback result says nothing about the proxy’s path. Compare the body through both routes. |
| Host monitor | curl measures total request time. Docker metadata, df and /proc/meminfo provide independent signals. flock serializes samples. | Inspect JSON fields and streaks before treating warnings as outages. |
| Recovery | A second lock serializes decisions. Repeated critical samples, an exited service, cooldown and budget gate a scoped Compose start. | Check the audit log, health code and fresh marker. Missing or ambiguous services require investigation. |
| Schedulers | User cron or a systemd timer starts a finite Bash process. | Check user PATH, working directory, timer state and journal. |

## Expected transitions

A stopped backend can leave a cached address that refuses connections. After DNS expiry the name can fail to resolve instead. Both can generate HTTP 502 while the proxy remains running. Restarting the backend restores the marker once the endpoint is discoverable. A bridge disconnection differs because the backend process can still serve itself. HTTP polling allows for both DNS refresh and process startup.

Nginx sends access and error logs to Docker. Raw snapshot directories stay private. Native checks use a disposable Nginx prefix and numeric upstream so they cover gateway behavior independently of Docker. See [troubleshooting](docs/troubleshooting.md) for scoped diagnostics.
