#!/usr/bin/env bash
set -euo pipefail
# shellcheck disable=SC2034,SC2154
umask 077
cd "$(dirname "${BASH_SOURCE[0]}")/.."
root=$PWD
project=athif-ir-lab
state=.lab
mkdir -p "$state"
die() {
  echo "$(date -u +%FT%TZ) $*" >&2
  exit 3
}
log() { echo "$(date -u +%FT%TZ) $*" >&2; }
need() {
  local tool
  for tool; do command -v "$tool" >/dev/null || die "Missing $tool"; done
}
usage() {
  [[ ${1:-} != --help ]] || {
    echo "Usage: $0 $2"
    exit 0
  }
}
defaults() {
  local key val
  while IFS='=' read -r key val || [[ -n $key ]]; do
    [[ -n $key && $key != \#* ]] || continue
    case $key in
    LAB_PORT | TIMEOUT | SLOW_MS | DISK_WARN | MEM_MIN | FAIL_LIMIT | MAX_TRIES | COOLDOWN | AUTO_RECOVER) ;;
    *) die "Unsupported key $key" ;;
    esac
    val=${!key:-$val}
    [[ $val =~ ^(0|[1-9][0-9]{0,6})$ ]] || die "Invalid $key"
    export "$key=$val"
  done <"$1"
}
if [[ -f .env ]]; then defaults .env; fi
defaults .env.example
((LAB_PORT >= 1024 && LAB_PORT <= 65535 && TIMEOUT > 0 && TIMEOUT <= 60 && DISK_WARN <= 100 && FAIL_LIMIT && MAX_TRIES && COOLDOWN && AUTO_RECOVER <= 1)) || die "Check configuration ranges"
url="http://127.0.0.1:$LAB_PORT/"
unset COMPOSE_PROFILES COMPOSE_FILE COMPOSE_PROJECT_NAME
dc() { docker compose --env-file /dev/null -p "$project" -f compose.yaml "$@"; }
engine() {
  local endpoint
  endpoint=${DOCKER_HOST:-$(timeout 5 docker context inspect --format '{{.Endpoints.docker.Host}}')} || return 1
  [[ $endpoint == unix://* && -z ${DOCKER_CONTEXT:-} ]] && timeout 6 docker info >/dev/null 2>&1
}
guard() {
  need docker timeout curl
  engine || die "Local Docker unavailable. Check context and daemon."
  dc version >/dev/null
  local ids id net service
  ids=$(docker ps -aq --filter "label=com.docker.compose.project=$project")
  for id in $ids; do
    service=$(docker inspect -f '{{index .Config.Labels "com.docker.compose.service"}}' "$id")
    [[ $service == proxy || $service == backend ]] || die "Unrecognized project service"
    [[ $(docker inspect -f '{{index .Config.Labels "com.docker.compose.project.working_dir"}}' "$id") == "$root" ]] || die "Project collision"
  done
  net=$(docker network ls -q --filter "name=^${project}_lab$")
  if [[ -n $net ]]; then
    [[ $(docker network inspect -f '{{index .Labels "com.docker.compose.project"}}' "$net") == "$project" && -n $ids ]] || die "Network collision or orphan. Inspect manually."
  fi
}
wait_http() {
  local end=$((SECONDS + 35)) code=""
  until ((SECONDS >= end)); do
    if code=$(curl --noproxy '*' -s --max-time "$TIMEOUT" -o "$state/check" -w '%{http_code}' "$url") && [[ $code == "$1" ]]; then
      if [[ $1 != 200 ]] || cmp -s backend/index.html "$state/check"; then
        log "HTTP $code verified"
        return 0
      fi
    fi
    sleep 1
  done
  log "Expected $1, last HTTP $code"
  return 1
}
service_state() {
  local id
  id=$(timeout 6 docker ps -aq --filter "label=com.docker.compose.project=$project" --filter "label=com.docker.compose.service=$1") || return 1
  [[ -n $id ]] || {
    echo absent
    return
  }
  timeout 5 docker inspect -f '{{.State.Status}} {{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$id"
}
append_log() {
  local file=$state/$1
  if [[ -f $file ]] && (($(stat -c%s "$file") >= 262144)); then mv -f "$file" "$file.1"; fi
  echo "$2" >>"$file"
}
incident_id() {
  [[ $1 =~ ^INC-00[1-6]$ ]] || die "Use INC-001 through INC-006"
}
