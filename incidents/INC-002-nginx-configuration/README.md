# INC-002 · Nginx configuration rejection

**Simulated support ticket** — A proposed route change fails deployment validation. Keep the current endpoint online.

**Objective** — Test a staged configuration, interpret a parser location and reload safely.

Start with a fresh healthy baseline. Use an ordinary Ubuntu account, disable scheduled recovery and run from the repository root. Confirm the marker and exit 0 before injecting a single fault.

```bash
bash scripts/start.sh
bash scripts/health-check.sh
bash scripts/simulate-incident.sh INC-002
```

**Expected symptoms** — A validation error with continued HTTP 200. This is a transient fault. Study the captured output or repeat the fixture.

## Investigation

Write your hypothesis first. Save the UTC time, command output and contrary observations in the [report template](../../docs/incident-report-template.md).

```bash
docker compose exec -T proxy nginx -t
docker compose logs --tail 20 proxy
grep -n 'include' nginx/nginx.conf
bash scripts/collect-evidence.sh INC-002
```

<details><summary>Diagnostic hint</summary>

Compare the filename in the failed check to the file used by the running process.

</details>

Open the [solution and cleanup procedure](solution.md) after recording your diagnosis.
