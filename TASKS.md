# Delivery ledger

- Completed — audit and planning.
- Pending — infrastructure, verification, scenarios, monitoring, recovery, tests, review, documentation and release checks.
- Failed — initial sandbox netlink check, repeated successfully outside sandbox.
- Blocked — Linux Docker CLI reports missing WSL integration.
- Completed — Compose and proxy definitions. Windows Docker client also found no running Desktop Linux engine.
- Completed — native fallback verified HTTP 200 → 502 → 200, refused upstream, invalid config, port conflict, file access and curl timeout. Scripts, incident fixtures, monitoring, recovery and test runner written.
- Failed then fixed — offline recovery fixture emitted the wrong curl format. Offline suite passed after correction.
- Completed — temporary ShellCheck 0.9.0, shfmt 3.8.0 and Compose 2.40.3 checks. Docker Hub manifest digests obtained.
- Blocked — Docker runtime, container evidence, GitHub workflow.
