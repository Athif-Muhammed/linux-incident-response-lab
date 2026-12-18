# INC-004 · File access failure

**Simulated support ticket** — A job cannot read its isolated input even though the file exists.

**Objective** — Interpret owner, group and mode and restore minimum access.

Start with a fresh healthy baseline. Use an ordinary Ubuntu account, disable scheduled recovery and run from the repository root. Confirm the marker and exit 0 before injecting a single fault.

```bash
bash scripts/start.sh
bash scripts/health-check.sh
bash scripts/simulate-incident.sh INC-004
```

**Expected symptoms** — Permission denied for a non-root reader. HTTP remains healthy. This is a transient fault. Study the captured output or repeat the fixture.

## Investigation

Write your hypothesis first. Save the UTC time, command output and contrary observations in the [report template](../../docs/incident-report-template.md).

```bash
id
umask
python3 tests/local_fault.py INC-004
bash scripts/collect-evidence.sh INC-004
```

<details><summary>Diagnostic hint</summary>

Compare the effective user with both stat snapshots. Consider the owner bits first.

</details>

Open the [solution and cleanup procedure](solution.md) after recording your diagnosis.
