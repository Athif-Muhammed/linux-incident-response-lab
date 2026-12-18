# Hardening review

| Boundary | Implementation | Operator verification |
|---|---|---|
| Ingress | Only 127.0.0.1 publishes the proxy | `docker compose port proxy 8080`, inspect ports and test locally |
| Process | UID and GID 101, no capabilities, no-new-privileges | `docker compose exec -T proxy id` and inspect HostConfig |
| Files | Read-only roots and bind mounts, 8 MiB temporary storage per service | Inspect Mounts and test nginx -t |
| Resource use | CPU, memory, PID limits and bounded Docker logs | `docker stats --no-stream`, inspect LogConfig |
| Recovery | Local context, project directory checks, fixed service names and limits | Review dry-run outcome and recovery JSON |
| Supply chain | Versioned multi-platform image digests and pinned checkout action | Review upstream fixes and scan both images before each release |

The backend changes the unprivileged port threshold inside its network namespace so a non-root web server can bind 80. The proxy uses 8080 internally. Its forwarded IP header replaces untrusted inbound values. This assumes clients connect directly. The bridge allows outbound traffic and does not defend against a hostile host. Docker DNS may forward unresolved names. Use only a trusted isolated training machine.

Check CPU and memory enforcement on the target VM. Version pins freeze vulnerabilities too. Review [official Nginx images](https://hub.docker.com/_/nginx) and [BusyBox](https://hub.docker.com/_/busybox), verify registry digests, update in a branch, rerun all incidents and inspect changed defaults. No vulnerability scan or live runtime isolation test has been performed here.
