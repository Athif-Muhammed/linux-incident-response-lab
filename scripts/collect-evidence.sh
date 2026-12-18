#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" "[INC-00N]"
(($# <= 1)) || die "One ID only"
if (($#)); then incident_id "$1"; fi
need mktemp curl
dir=$(mktemp -d "evidence/${1:-snapshot}-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")
log "Private capture $dir"
date -u +%FT%TZ >"$dir/time"
curl --noproxy '*' -si --max-time "$TIMEOUT" "$url" >"$dir/http" || log "HTTP unavailable"
rc=0
bash scripts/health-check.sh --json >"$dir/health.json" || rc=$?
echo "$rc" >"$dir/exit"
guard
dc ps -a >"$dir/states"
dc logs --timestamps --tail 100 >"$dir/logs" 2>&1
docker network inspect "${project}_lab" -f '{{range .Containers}}{{println .Name}}{{end}}' >"$dir/network"
for service in backend proxy; do service_state "$service"; done >"$dir/inspect"
log "Capture complete. Review before sharing."
