#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" "--confirm"
[[ $# == 1 && $1 == --confirm ]] || die "Pass --confirm to remove only this project's containers and bridge"
guard
log "Removing $project containers and network"
dc down --timeout 8
