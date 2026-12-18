# INC-005 · Bridge connectivity failure

**Simulated support ticket** — The application process appears alive but the gateway cannot reach it.

**Objective** — Separate process health from network membership, resolution and TCP reachability.

Start with a fresh healthy baseline. Use an ordinary Ubuntu account, disable scheduled recovery and run from the repository root. Confirm the marker and exit 0 before injecting a single fault.

```bash
bash scripts/start.sh
bash scripts/health-check.sh
bash scripts/simulate-incident.sh INC-005
```

**Expected symptoms** — HTTP 502 with the backend process still running. The fault persists until recovery.

## Investigation

Write your hypothesis first. Save the UTC time, command output and contrary observations in the [report template](../../docs/incident-report-template.md).

```bash
docker network inspect athif-ir-lab_lab
docker compose exec -T proxy getent hosts backend
docker compose exec -T proxy wget -T 3 -qO- http://backend/
docker compose logs --tail 20 proxy
bash scripts/collect-evidence.sh INC-005
```

<details><summary>Diagnostic hint</summary>

Compare the container list to the bridge endpoints. What does the local health probe actually cover?

</details>

Open the [solution and cleanup procedure](solution.md) after recording your diagnosis.
