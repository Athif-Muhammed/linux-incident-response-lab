# Working agreements

Use Bash 5, strict mode, quoted expansions, bounded waits and explicit exit codes. Keep configuration as data. Run bash -n, ShellCheck and shfmt where installed, then native tests and isolated integration tests. Restore healthy services on failure. Record failed and blocked checks in TASKS.md.
Use only local Docker and the reserved project. Check ownership before mutations. Never modify host services, firewall, DNS or unrelated resources. Ask before installing, enabling timers or deleting resources. Bind loopback only. Keep raw evidence private. Separate tickets from solutions, timestamp observations in UTC and distinguish expected from observed outcomes. Review staged changes before committing.
