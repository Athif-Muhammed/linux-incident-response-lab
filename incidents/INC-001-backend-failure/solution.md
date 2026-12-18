# INC-001 · Simulated incident report

| Field | Record |
|---|---|
| Severity | SEV-2 · lab endpoint unavailable |
| Environment | Ubuntu Server, local Docker Compose target |
| Expected impact | HTTP 502 while the proxy is still listening. |
| Execution | Native analogue verified with Python upstream. Docker state inspection pending. |
| Compose detection and recovery times | Pending measurement |

## Investigation timeline

The following is a run plan. Record observed UTC times from the incident transcript and snapshots in `evidence/` when executed.

1. Capture a healthy marker and container state.
2. Compare the first fault observation with the preceding snapshot. Which component generated the response? Look for a refused connection or a resolver error.
3. Apply the scoped fix below and collect an independent post-check.

## Injected root cause

The exercise stops the backend. The proxy can accept requests but cannot open an upstream connection or resolve the detached endpoint.

## Resolution and cleanup

Start only the backend with `docker compose start backend`. Allow for DNS cache expiry.

```bash
bash scripts/recover.sh INC-001
bash scripts/health-check.sh --json
bash scripts/collect-evidence.sh INC-001
```

**Verification** — Confirm the backend is running and a fresh access log entry shows 200. Compare proxy IDs before and after. Leave the lab healthy for the next ticket. Use `make stop` after the session. Keep raw captures private.

**Prevention** — Alert on the application marker and container state together. Preserve the exit code before starting a service.

**Lesson** — A 502 narrows the search to the gateway path. Logs and service state separate likely causes.

See [available evidence](../../evidence/README.md) for the scope of completed tests.
