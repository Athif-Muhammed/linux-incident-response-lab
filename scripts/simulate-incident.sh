#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" "INC-00N"
[[ $# == 1 ]] || die "One incident required"
incident_id "$1"
[[ $AUTO_RECOVER == 0 ]] || die "Disable automatic recovery for exercises"
guard
wait_http 200
bash scripts/health-check.sh
bash scripts/collect-evidence.sh "$1"
file=$(mktemp "evidence/$1-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")
log "Recording $1 to $file"
exec > >(tee "$file") 2>&1
log "Inject $1"
case $1 in
INC-001)
  dc stop backend
  wait_http 502
  dc logs --tail 12 proxy
  service_state backend
  ;;
INC-002)
  # Expand variables only inside the container.
  # shellcheck disable=SC2016
  if output=$(dc exec -T proxy sh -ec '
      dir=$(mktemp -d)
      trap '\''rm -f "$dir/test.conf"; rmdir "$dir"'\'' EXIT
      cp /etc/nginx/nginx.conf "$dir/test.conf"
      echo "invalid_lab_directive;" >> "$dir/test.conf"
      nginx -t -c "$dir/test.conf"
    ' 2>&1); then die "Bad config accepted"; fi
  echo "$output"
  grep -q 'unknown directive.*invalid_lab_directive' <<<"$output"
  dc exec -T proxy nginx -t
  ;;
INC-003 | INC-004)
  need python3 ss
  python3 tests/local_fault.py "$1"
  ;;
INC-005)
  docker network disconnect "${project}_lab" "$(dc ps -q backend)"
  wait_http 502
  docker network inspect "${project}_lab" -f '{{range .Containers}}{{println .Name}}{{end}}'
  if dc exec -T proxy wget -T 3 -qO- http://backend/; then die "Unexpected connectivity"; fi
  dc exec -T proxy getent hosts backend || log "Name unavailable"
  ;;
INC-006)
  bash scripts/system-report.sh
  rc=0
  DISK_WARN=0 bash scripts/health-check.sh --json || rc=$?
  [[ $rc == 1 ]] || die "Expected warning"
  ;;
esac
log "Observed $1"
bash scripts/collect-evidence.sh "$1"
log "Run bash scripts/recover.sh $1 for recovery and verification"
