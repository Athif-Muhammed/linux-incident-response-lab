# INC-006 · Resource threshold warning

**Simulated support ticket** — A storage alarm fires during normal traffic. Establish whether capacity is at risk.

**Objective** — Compare filesystem usage, directory sizes, memory and per-process demand.

Start with a fresh healthy baseline. Use an ordinary Ubuntu account, disable scheduled recovery and run from the repository root. Confirm the marker and exit 0 before injecting a single fault.

```bash
bash scripts/start.sh
bash scripts/health-check.sh
bash scripts/simulate-incident.sh INC-006
```

**Expected symptoms** — Warning exit 1 while requests still succeed. This is a transient fault. Study the captured output or repeat the fixture.

## Investigation

Write your hypothesis first. Save the UTC time, command output and contrary observations in the [report template](../../docs/incident-report-template.md).

```bash
df -h .
du -sh .lab evidence
free -m
uptime
ps -eo pid,comm,%mem,%cpu --sort=-%mem | head
docker stats --no-stream $(docker compose ps -q)
bash scripts/collect-evidence.sh INC-006
```

<details><summary>Diagnostic hint</summary>

Compare the recorded disk percentage to the invocation’s threshold. Which process or directory is largest?

</details>

Open the [solution and cleanup procedure](solution.md) after recording your diagnosis.
