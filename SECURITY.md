# Security policy

Use a dedicated local VM with a trusted account. Anyone controlling a rootful Docker API can start a container with host directories mounted and modify host files. Treat docker group membership as root-equivalent. See [Docker’s Linux post-install guidance](https://docs.docker.com/engine/install/linux-postinstall/).

- Reserve the project namespace and use the wrappers. Docker labels help prevent mistakes but are forgeable by other daemon users.
- The proxy publishes IPv4 loopback only. Local users and other processes on the host can still connect. Use an up-to-date engine and verify bindings. See [Docker port publishing](https://docs.docker.com/engine/network/port-publishing/).
- No privileged mode, host socket, writable project mounts or secrets are required. Do not run the toolkit as root or source an untrusted .env.
- Keep the workspace, including .lab, private and trusted. Never attach raw incident logs to a public issue.

Report vulnerabilities privately to the repository owner via GitHub private vulnerability reporting when available. Include reproducible steps with dummy data. See [hardening notes](docs/security-hardening.md).
