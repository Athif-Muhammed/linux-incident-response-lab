# INC-006 · Simulated incident report

| Field | Record |
|---|---|
| Severity | SEV-3 · isolated fault or warning |
| Environment | Ubuntu Server, local Docker Compose target |
| Expected impact | Warning exit 1 while requests still succeed. |
| Execution | Warning transition verified with offline doubles. Live Docker statistics pending. |
| Compose detection and recovery times | Pending measurement |

## Investigation timeline

The following is a run plan. Record observed UTC times from the incident transcript and snapshots in `evidence/` when executed.

1. Capture a healthy marker and container state.
2. Compare the first fault observation with the preceding snapshot. Compare the recorded disk percentage to the invocation’s threshold. Which process or directory is largest?
3. Apply the scoped fix below and collect an independent post-check.

## Injected root cause

A one-command DISK_WARN=0 override forces a warning without allocating storage.

## Resolution and cleanup

Let the override expire and repeat the check with normal thresholds. No files need to be purged.

```bash
bash scripts/recover.sh INC-006
bash scripts/health-check.sh --json
bash scripts/collect-evidence.sh INC-006
```

**Verification** — Compare JSON samples, confirm exit 0 and check the original disk usage remains below the normal threshold. Leave the lab healthy for the next ticket. Use `make stop` after the session. Keep raw captures private.

**Prevention** — Set thresholds from a baseline and bound retained logs.

**Lesson** — An alarm can be correct for its configured rule while capacity is adequate.

See [available evidence](../../evidence/README.md) for the scope of completed tests.
