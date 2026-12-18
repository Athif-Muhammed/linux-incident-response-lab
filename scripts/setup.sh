#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" ""
(($# == 0)) || die "No arguments expected"
need ss ip flock free df awk grep stat cmp mktemp
guard
dc config -q
ss -ltn "sport = :$LAB_PORT"
log "Configuration valid. Check listener ownership before start."
