#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" "--dry-run | --auto | INC-00N"
[[ $# == 1 ]] || die "Specify recovery mode or incident"
need flock
exec 8>"$state/recovery.lock"
flock -n 8 || die "Recovery already active"
audit() {
  log "$*"
  append_log recovery.jsonl "{\"utc\":\"$(date -u +%FT%TZ)\",\"action\":\"$*\"}"
}
case $1 in
--auto | --dry-run)
  [[ $1 == --dry-run || $AUTO_RECOVER == 1 ]] || die "AUTO_RECOVER is disabled"
  result=0
  bash scripts/health-check.sh >&2 || result=$?
  ((result == 2)) || exit "$result"
  read -r level target count <"$state/status"
  [[ $level == critical && ($target == backend || $target == proxy) ]] || {
    audit ineligible
    exit 2
  }
  ((count >= FAIL_LIMIT)) || {
    audit "waiting $target"
    exit 2
  }
  tries=0
  last=0
  if [[ -s $state/budget ]]; then read -r tries last <"$state/budget"; fi
  now=$(date +%s)
  ((tries < MAX_TRIES && now - last >= COOLDOWN)) || {
    audit "limited $target"
    exit 2
  }
  guard
  [[ $(service_state "$target") == exited* ]] || die "State changed"
  if [[ $1 == --dry-run ]]; then
    audit "would start $target"
    exit 2
  fi
  echo "$((tries + 1)) $now" >"$state/budget"
  audit "attempt $target $((tries + 1))"
  if dc start "$target" && wait_http 200; then
    result=0
    bash scripts/health-check.sh >&2 || result=$?
    if ((result < 2)); then
      audit "restored $target"
      exit "$result"
    fi
  fi
  audit "failed $target"
  exit 2
  ;;
*) incident_id "$1" ;;
esac
guard
audit "manual $1"
case $1 in
INC-001) dc start backend ;;
INC-002)
  dc exec -T proxy nginx -t
  dc exec -T proxy nginx -s reload
  ;;
INC-003 | INC-004 | INC-006) log "Transient exercise. Checking baseline." ;;
INC-005)
  id=$(dc ps -q backend)
  [[ -n $id ]] || die "Backend must be running"
  if ! docker network inspect "${project}_lab" -f '{{range .Containers}}{{println .Name}}{{end}}' | grep -Fx "$(docker inspect -f '{{.Name}}' "$id" | cut -c2-)"; then
    docker network connect --alias backend "${project}_lab" "$id"
  fi
  ;;
esac
wait_http 200
audit "HTTP restored $1"
bash scripts/health-check.sh
