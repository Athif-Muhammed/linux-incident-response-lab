#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" "[--json]"
[[ $# == 0 || ($# == 1 && $1 == --json) ]] || die "Expected --json or no arguments"
need curl flock awk df cmp timeout
exec 9>"$state/health.lock"
flock -w 10 9 || die "Monitor busy"
docker_ok=false
backend=unknown
proxy=unknown
health=unknown
if engine 2>/dev/null; then
  docker_ok=true
  b=$(service_state backend) || b=unknown
  p=$(service_state proxy) || p=unknown
  read -r backend health <<<"$b"
  proxy=${p%% *}
fi
rc=0
response=$(curl --noproxy '*' -s --connect-timeout "$TIMEOUT" --max-time "$TIMEOUT" -o "$state/body" -w '%{http_code} %{time_total}' "$url") || rc=$?
read -r http seconds <<<"$response"
ms=$(LC_ALL=C awk -v t="$seconds" 'BEGIN {printf "%.0f",t*1000}')
disk=$(df -P . | awk 'END {print $5+0}')
memory=$(awk '/^MemAvailable:/ {print int($2/1024)}' /proc/meminfo)
[[ -n $memory ]] || die "MemAvailable missing"
level=healthy
code=0
if ((disk >= DISK_WARN || memory < MEM_MIN || ms >= SLOW_MS)); then
  level=warning
  code=1
fi
if [[ $backend != running || $proxy != running || $health == unhealthy || $http != 200 || $rc != 0 ]] || ! cmp -s backend/index.html "$state/body"; then
  level=critical
  code=2
fi
target=none
if [[ $backend == exited && $proxy == running ]]; then target=backend; fi
if [[ $proxy == exited && $backend == running ]]; then target=proxy; fi
prev=healthy
old=none
count=0
if [[ -s $state/status ]]; then read -r prev old count <"$state/status"; fi
event=sample
if ((code == 2)); then
  if [[ $prev != critical || $target != "$old" ]]; then
    count=0
    event=failure
  fi
  count=$((count + 1))
  if ((count >= FAIL_LIMIT)); then event=repeated; fi
else
  count=0
  if [[ $prev == critical || ($prev == warning && $level == healthy) ]]; then event=recovered; fi
  echo "0 0" >"$state/budget"
fi
echo "$level $target $count" >"$state/status.tmp"
mv "$state/status.tmp" "$state/status"
stamp=$(date -u +%FT%TZ)
json=$(printf '{"utc":"%s","level":"%s","event":"%s","docker":%s,"proxy":"%s","backend":"%s","health":"%s","http":"%s","curl":%d,"ms":%d,"disk_pct":%d,"available_mib":%d,"streak":%d,"target":"%s"}' "$stamp" "$level" "$event" "$docker_ok" "$proxy" "$backend" "$health" "$http" "$rc" "$ms" "$disk" "$memory" "$count" "$target")
append_log health.jsonl "$json"
if [[ $# == 1 ]]; then echo "$json"; else
  echo "$stamp $level ($event, streak $count) HTTP $http in ${ms}ms curl=$rc docker=$docker_ok proxy=$proxy backend=$backend/$health disk=$disk% available=${memory}MiB"
fi
exit "$code"
