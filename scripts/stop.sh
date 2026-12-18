#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" ""
(($# == 0)) || die "No arguments expected"
guard
log "Stopping $project"
dc stop
