# Delivery and verification ledger

## Completed locally

- [x] Ubuntu WSL2 audit, planning, namespace and Git inspection.
- [x] Reverse proxy and backend definitions, registry manifest digest checks and offline Compose 2.40.3 validation.
- [x] Native HTTP 200 → 502 → 200 with connection refusal and marker verification. Three successful executions including two consecutive repeats. The original [transcript](evidence/native.txt) is retained.
- [x] Native invalid configuration rejection, successful correction, socket collision and reuse, stalled HTTP timeout and unprivileged file recovery. Standalone INC-003 and INC-004 fixtures executed separately.
- [x] Six exercise scripts and separate tickets and reports, monitor, recovery, diagnostics, tests, CI definition and operator documentation.
- [x] Bash syntax, ShellCheck 0.9.0 and shfmt 3.8.0. Offline tests exercised states, timeout handling, transitions, input validation, cleanup refusal, cooldown, retry limits, targeted recovery and log rotation.
- [x] Host Nginx still active after native repeats. No listeners observed on host 8080 or 8081 at recheck.
- [x] Local release review of executable bits, links and evidence exclusions.

## Failed attempts and resolution

- Initial sandbox network inspection and native bind were denied. Authorized host checks and disposable loopback tests succeeded.
- The initial offline recovery fixture emitted timing data when only status was requested. Corrected the test double and reran successfully.
- Initial lint found unresolved relative sources. Configured ShellCheck’s source search path and documented intentional in-container expansion. Formatting applied and checks repeated.

## Blocked

- [ ] Linux Docker Desktop integration is unavailable and the Windows client found no running Linux engine. Full integration preflight exited 3. No containers were started. All six Compose exercises, runtime isolation, live DNS, service recovery, statistics and cleanup verification remain pending.
- [ ] GitHub Actions requires an authorized publication. No workflow run claimed.

## Pending operator validation

- [ ] On a Docker-capable Ubuntu host follow [getting started](docs/getting-started.md), run `make test` twice, inspect private snapshots, then `make cleanup CONFIRM=yes`. Compare unrelated service states and network inventory.
- [ ] Measure manual and automatic recovery separately. Review digest updates and scan images. Benchmark a 4 GiB guest. Test optional monitoring only if desired.
- [ ] Complete the [independent CV assessment](docs/portfolio.md) and publish reviewed evidence. No remote or push is configured.
