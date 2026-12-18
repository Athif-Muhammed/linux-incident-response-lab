# INC-001 · Backend service failure

**Simulated support ticket** — The homepage returns a gateway error. Determine whether the edge or application failed.

**Objective** — Relate HTTP response codes to process state and upstream logs.

Start with a fresh healthy baseline. Use an ordinary Ubuntu account, disable scheduled recovery and run from the repository root. Confirm the marker and exit 0 before injecting a single fault.

```bash
bash scripts/start.sh
bash scripts/health-check.sh
bash scripts/simulate-incident.sh INC-001
```

**Expected symptoms** — HTTP 502 while the proxy is still listening. The fault persists until recovery.

## Investigation

Write your hypothesis first. Save the UTC time, command output and contrary observations in the [report template](../../docs/incident-report-template.md).

```bash
docker compose ps -a
docker inspect -f '{{.State.Status}} {{.State.ExitCode}}' "$(docker compose ps -aq backend)"
docker compose logs --tail 30 proxy
bash scripts/collect-evidence.sh INC-001
```

<details><summary>Diagnostic hint</summary>

Which component generated the response? Look for a refused connection or a resolver error.

</details>

Open the [solution and cleanup procedure](solution.md) after recording your diagnosis.
