#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" "[INC-00N|--static|--native]"
(($# <= 1)) || die "Too many arguments"
for file in scripts/*.sh; do bash -n "$file"; done
if command -v shellcheck >/dev/null; then shellcheck -P scripts -x scripts/*.sh; else log "ShellCheck unavailable"; fi
if command -v shfmt >/dev/null; then shfmt -i 2 -d scripts/*.sh; else log "shfmt unavailable"; fi
case ${1:-} in
--static)
  python3 tests/monitor.py
  exit
  ;;
--native)
  python3 tests/native.py
  exit
  ;;
"") cases=(INC-00{1..6}) ;;
*)
  incident_id "$1"
  cases=("$1")
  ;;
esac
[[ $AUTO_RECOVER == 0 ]] || die "Disable auto recovery during tests"
bash scripts/setup.sh
other_services() {
  docker ps -a --format '{{.ID}} {{.State}} {{.Label "com.docker.compose.project"}}' |
    awk -v project="$project" '$3 != project { print $1, $2 }' | sort
}
before=$(other_services)
bash scripts/start.sh
proxy_id=$(dc ps -q proxy)
[[ $(dc port proxy 8080) == "127.0.0.1:$LAB_PORT" ]] || die "Unexpected proxy binding"
current=
restore() {
  local rc=$?
  trap - EXIT
  if ((rc)); then
    log "FAIL $current (exit $rc)"
    bash scripts/collect-evidence.sh || true
    if [[ -n $current ]]; then bash scripts/recover.sh "$current" || log "Manual recovery required"; fi
    wait_http 200 || log "Lab still unhealthy"
  fi
  exit "$rc"
}
trap restore EXIT
trap 'exit 130' INT TERM
summary=$(mktemp evidence/test-XXXXXX)
expect() {
  local expected=$1 rc=0
  shift
  "$@" || rc=$?
  [[ $rc == "$expected" ]] || die "Expected exit $expected, got $rc"
}
for current in "${cases[@]}"; do
  log "Testing $current"
  expect 0 bash scripts/health-check.sh
  bash scripts/simulate-incident.sh "$current"
  case $current in
  INC-001 | INC-005)
    wait_http 502
    expect 2 bash scripts/health-check.sh
    if [[ $current == INC-001 ]]; then
      [[ $(service_state backend) == exited* ]]
      dc logs --tail 100 proxy 2>&1 | grep -Ei 'upstream|could not be resolved' >/dev/null
      expect 2 env FAIL_LIMIT=1 bash scripts/recover.sh --dry-run
      [[ $(service_state backend) == exited* ]]
    fi
    ;;
  *) wait_http 200 ;;
  esac
  bash scripts/recover.sh "$current"
  wait_http 200
  expect 0 bash scripts/health-check.sh
  [[ $(dc ps -q proxy) == "$proxy_id" ]] || die "Proxy was replaced"
  if [[ $current == INC-005 ]]; then
    dc exec -T proxy wget -T 3 -qO- http://backend/ | cmp - backend/index.html
  fi
  bash scripts/collect-evidence.sh "$current"
  echo "$(date -u +%FT%TZ) $current passed" | tee -a "$summary"
  current=
done
expect 3 bash scripts/cleanup.sh
wait_http 200
after=$(other_services)
[[ $before == "$after" ]] || die "Unrelated container states changed during the run. Investigate independently."
log "Unrelated container IDs and states unchanged"
