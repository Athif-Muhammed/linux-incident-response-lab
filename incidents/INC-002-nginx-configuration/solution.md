# INC-002 · Simulated incident report

| Field | Record |
|---|---|
| Severity | SEV-3 · isolated fault or warning |
| Environment | Ubuntu Server, local Docker Compose target |
| Expected impact | A validation error with continued HTTP 200. |
| Execution | Native rejection and correction verified. Container reload pending. |
| Compose detection and recovery times | Pending measurement |

## Investigation timeline

The following is a run plan. Record observed UTC times from the incident transcript and snapshots in `evidence/` when executed.

1. Capture a healthy marker and container state.
2. Compare the first fault observation with the preceding snapshot. Compare the filename in the failed check to the file used by the running process.
3. Apply the scoped fix below and collect an independent post-check.

## Injected root cause

The temporary copy contains an unknown directive at main scope. Validation rejects it before reload.

## Resolution and cleanup

Discard the failed copy, as the fixture does on exit. Test the mounted original with `nginx -t` inside the proxy, then send `nginx -s reload` there.

```bash
bash scripts/recover.sh INC-002
bash scripts/health-check.sh --json
bash scripts/collect-evidence.sh INC-002
```

**Verification** — Check validation succeeds and the marker still returns. Look for startup errors after reload. Leave the lab healthy for the next ticket. Use `make stop` after the session. Keep raw captures private.

**Prevention** — Run syntax checks in CI before changing running workers.

**Lesson** — A rejected candidate can leave the current workers serving normally.

See [available evidence](../../evidence/README.md) for the scope of completed tests.
