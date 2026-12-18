# INC-003 · Simulated incident report

| Field | Record |
|---|---|
| Severity | SEV-3 · isolated fault or warning |
| Environment | Ubuntu Server, local Docker Compose target |
| Expected impact | Address already in use. The main service stays available. |
| Execution | Standalone socket exercise verified. Compose baseline pending. |
| Compose detection and recovery times | Pending measurement |

## Investigation timeline

The following is a run plan. Record observed UTC times from the incident transcript and snapshots in `evidence/` when executed.

1. Capture a healthy marker and container state.
2. Compare the first fault observation with the preceding snapshot. Read the two socket snapshots. Who owned the port at the failed bind?
3. Apply the scoped fix below and collect an independent post-check.

## Injected root cause

A Python fixture holds a kernel-selected loopback port while a second socket requests the same address.

## Resolution and cleanup

The fixture closes only its own first listener and starts a replacement on the same port. Never kill a PID inferred from a port number.

```bash
bash scripts/recover.sh INC-003
bash scripts/health-check.sh --json
bash scripts/collect-evidence.sh INC-003
```

**Verification** — Look for errno 98 and a successful replacement listener. After exit check the recorded port with `ss -ltnp`. Leave the lab healthy for the next ticket. Use `make stop` after the session. Keep raw captures private.

**Prevention** — Check listeners before deployment and reserve distinct ports.

**Lesson** — Binding is scoped to protocol, address and port. A check alone cannot reserve a port.

See [available evidence](../../evidence/README.md) for the scope of completed tests.
