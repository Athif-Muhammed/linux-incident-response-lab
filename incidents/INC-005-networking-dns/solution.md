# INC-005 · Simulated incident report

| Field | Record |
|---|---|
| Severity | SEV-2 · lab endpoint unavailable |
| Environment | Ubuntu Server, local Docker Compose target |
| Expected impact | HTTP 502 with the backend process still running. |
| Execution | Pending Docker execution. |
| Compose detection and recovery times | Pending measurement |

## Investigation timeline

The following is a run plan. Record observed UTC times from the incident transcript and snapshots in `evidence/` when executed.

1. Capture a healthy marker and container state.
2. Compare the first fault observation with the preceding snapshot. Compare the container list to the bridge endpoints. What does the local health probe actually cover?
3. Apply the scoped fix below and collect an independent post-check.

## Injected root cause

The backend was disconnected from the project bridge. Its loopback probe may still work while the proxy loses the route and service alias.

## Resolution and cleanup

Reconnect the existing backend endpoint with `docker network connect --alias backend athif-ir-lab_lab "$(docker compose ps -q backend)"` if absent.

```bash
bash scripts/recover.sh INC-005
bash scripts/health-check.sh --json
bash scripts/collect-evidence.sh INC-005
```

**Verification** — Repeat getent and wget from the proxy, inspect both endpoints and verify the external marker. Leave the lab healthy for the next ticket. Use `make stop` after the session. Keep raw captures private.

**Prevention** — Use service aliases and test the full path after network changes.

**Lesson** — An internal loopback check cannot prove reachability from another namespace.

See [available evidence](../../evidence/README.md) for the scope of completed tests.
