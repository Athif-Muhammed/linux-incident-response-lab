# Portfolio material · Athif Muhammed

**GitHub description** — Ubuntu incident response lab with a Docker Compose proxy stack, Bash monitoring, six troubleshooting exercises and a reproducible native Nginx outage test.

**Topics** — linux, ubuntu, bash, nginx, docker-compose, incident-response, troubleshooting, monitoring, system-administration, devops

## CV entry

**Linux Infrastructure & Incident Response Lab | Ubuntu, Bash, Docker Compose, Nginx**

- Reproduced HTTP 200 → 502 → 200 using native Nginx and a local Python backend, confirming connection refusal in the error log.
- Built Bash health checks with JSON output and tested warning, timeout, recovery and retry controls using offline test doubles.
- Defined a digest-pinned Compose stack and six troubleshooting exercises covering services, configuration, ports, permissions, networking and storage thresholds.

## LinkedIn

I built an Ubuntu troubleshooting lab to practice turning a support ticket into a diagnosis and a verified fix. A native Nginx test captured a gateway failure and recovery. I also implemented service checks, bounded recovery and six Compose-based practice workflows. The repository distinguishes completed local tests from pending container runs.

## 60-second interview explanation

I wanted to explain why a web request failed before deciding what to restart. My lab puts Nginx in front of a small backend. I first check the response code and body, then compare the gateway error with service state and network membership. In a native Ubuntu test I stopped the local Python upstream, observed a 502 and confirmed a refused connection. Starting the backend again restored the expected body. I wrote a Bash monitor with JSON output and tested its decision logic using controlled inputs. A running but unreachable service is deliberately ineligible for automatic restart. The Compose configuration validates offline. I still need to verify container discovery and the exercise suite against a live engine.

## Three-minute demo plan

| Time | Action |
|---|---|
| 0:00–0:30 | Sketch the proxy, service alias and private backend. Define success by marker. |
| 0:30–1:15 | Run `bash scripts/run-tests.sh --native`. Explain the temporary ports and read the access entries. |
| 1:15–2:00 | Compare the upstream refusal with the missing-endpoint hypothesis. Show the INC-005 investigation commands. |
| 2:00–2:40 | Run `bash scripts/run-tests.sh --static` and show how a retry cap is tested. |
| 2:40–3:00 | Show the evidence register and name the live checks still needed. |

**Skills** — Linux sockets, permissions, service isolation, reverse proxying, Bash scripting, monitoring, evidence handling and incident communication.

**Relevant roles** — Linux system administration, infrastructure support, NOC, cloud support and DevOps internships.

## Independent assessment before using the CV entry

- [ ] Start the stack from a clean Ubuntu checkout and explain every binding and mount.
- [ ] Complete each of the six tickets without reading its solution first.
- [ ] Distinguish stopped backend from missing bridge endpoint using logs, state and DNS.
- [ ] Reject a bad Nginx candidate and reload a validated configuration.
- [ ] Identify the fixture listener and explain owner/group permissions without root.
- [ ] Explain an alarm using df, du, free, ps and container statistics.
- [ ] Predict monitor exit codes and demonstrate dry-run behavior without changing a service.
- [ ] Repeat the full suite, verify cleanup and compare unrelated service states.
- [ ] Write a sanitized report with measured UTC times and explain it in three minutes.
- [ ] Update the evidence register and CV wording only for results you personally verified.
