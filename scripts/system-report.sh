#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
usage "${1:-}" ""
(($# == 0)) || die "No arguments expected"
need df du free ps uptime ip ss
log "Resource snapshot"
df -h .
du -sh "$state" evidence
free -m
uptime
ps -eo pid,comm,%cpu,%mem --sort=-%mem | head -n 12 || true
ip -br link || log "Network inspection unavailable"
ss -ltn "sport = :$LAB_PORT" || log "Listener inspection unavailable"
if engine 2>/dev/null; then
  mapfile -t ids < <(dc ps -q)
  if ((${#ids[@]})); then docker stats --no-stream "${ids[@]}"; fi
else log "Docker unavailable"; fi
