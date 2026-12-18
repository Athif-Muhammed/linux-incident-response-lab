#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" ""
(($# == 0)) || die "No arguments expected"
bash scripts/system-report.sh
guard
dc ps -a
dc exec -T proxy nginx -t || log "Check proxy configuration"
dc exec -T proxy getent hosts backend || log "DNS lookup failed"
dc exec -T proxy wget -T 3 -qO- http://backend/ || log "Backend unreachable"
docker network inspect "${project}_lab" -f '{{range .Containers}}{{println .Name}}{{end}}'
dc logs --tail 40 --timestamps
bash scripts/health-check.sh
