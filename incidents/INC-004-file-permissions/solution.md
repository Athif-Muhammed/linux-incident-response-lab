# INC-004 · Simulated incident report

| Field | Record |
|---|---|
| Severity | SEV-3 · isolated fault or warning |
| Environment | Ubuntu Server, local Docker Compose target |
| Expected impact | Permission denied for a non-root reader. HTTP remains healthy. |
| Execution | Standalone permission denial and restored read verified. Compose baseline pending. |
| Compose detection and recovery times | Pending measurement |

## Investigation timeline

The following is a run plan. Record observed UTC times from the incident transcript and snapshots in `evidence/` when executed.

1. Capture a healthy marker and container state.
2. Compare the first fault observation with the preceding snapshot. Compare the effective user with both stat snapshots. Consider the owner bits first.
3. Apply the scoped fix below and collect an independent post-check.

## Injected root cause

The fixture creates its own temporary file, then mode 000 removes access even for its owner.

## Resolution and cleanup

The fixture reasserts the caller’s UID and primary GID using chown and sets mode 600. Ownership was already correct. The mode change restores access.

```bash
bash scripts/recover.sh INC-004
bash scripts/health-check.sh --json
bash scripts/collect-evidence.sh INC-004
```

**Verification** — Confirm the second stat reports 600 and the read succeeds before automatic temporary directory cleanup. Leave the lab healthy for the next ticket. Use `make stop` after the session. Keep raw captures private.

**Prevention** — Set a restrictive umask and test permissions under the service identity.

**Lesson** — Ownership and permission bits answer different questions. Root may hide an access problem.

See [available evidence](../../evidence/README.md) for the scope of completed tests.
