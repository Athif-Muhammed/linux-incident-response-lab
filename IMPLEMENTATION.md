# Delivery plan

1. Audit Ubuntu, Docker, sockets and Git. Reserve a unique Compose namespace.
2. Define two constrained containers and validate the proxy.
3. Poll the backend marker. Use a private native test if Docker is unavailable.
4. Implement one reversible fault at a time.
5. Share configuration, evidence and health state across Bash tools.
6. Gate recovery by service, streak, budget and cooldown.
7. Exercise faults with assertions and rollback.
8. Review isolation, lint, evidence and CI.
9. Write practice tickets, solutions and interview material.
10. Inspect Git history and document publication.

Initial audit found Ubuntu 24.04.3 WSL2, 20 CPUs, about 11.5 GiB RAM and 42 GiB workspace free. Existing HTTP and SSH listeners are out of scope. Linux ports 8080 and 8081 appeared free. Native nginx 1.24, curl, Python and Make available. Linux Docker integration, ShellCheck and shfmt unavailable. Repository already initialized on main.
