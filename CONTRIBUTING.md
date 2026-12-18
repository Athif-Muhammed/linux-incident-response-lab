# Contributing

Use a dedicated checkout and read [AGENTS.md](AGENTS.md). Describe the symptom, reproduction, expected state, rollback and test output in each change. Preserve known-good configuration and test failures in disposable copies.

Run `bash scripts/run-tests.sh --static`, `docker compose config -q`, then the full integration suite twice in an isolated VM. Format with `shfmt -i 2 -w scripts/*.sh`. Review `git diff --check`, staged files and evidence for private data. Document any checks you could not execute.
