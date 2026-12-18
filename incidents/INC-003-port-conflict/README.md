# INC-003 · Loopback port conflict

**Simulated support ticket** — A second listener cannot start on a temporary local TCP port.

**Objective** — Read socket ownership, reproduce bind failure and release a port safely.

Start with a fresh healthy baseline. Use an ordinary Ubuntu account, disable scheduled recovery and run from the repository root. Confirm the marker and exit 0 before injecting a single fault.

```bash
bash scripts/start.sh
bash scripts/health-check.sh
bash scripts/simulate-incident.sh INC-003
```

**Expected symptoms** — Address already in use. The main service stays available. This is a transient fault. Study the captured output or repeat the fixture.

## Investigation

Write your hypothesis first. Save the UTC time, command output and contrary observations in the [report template](../../docs/incident-report-template.md).

```bash
ss -ltnp
docker compose ps
python3 tests/local_fault.py INC-003
bash scripts/collect-evidence.sh INC-003
```

<details><summary>Diagnostic hint</summary>

Read the two socket snapshots. Who owned the port at the failed bind?

</details>

Open the [solution and cleanup procedure](solution.md) after recording your diagnosis.
