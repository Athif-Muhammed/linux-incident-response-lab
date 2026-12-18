#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" ""
(($# == 0)) || die "No arguments expected"
guard
dc config -q
dc up -d --no-recreate
dc exec -T proxy nginx -t
wait_http 200
