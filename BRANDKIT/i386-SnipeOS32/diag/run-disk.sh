#!/bin/bash
# Offline disk SMART report — live-safe.
# Usage:
#   sudo /diag/run-disk.sh          # identity + health + attributes
#   sudo /diag/run-disk.sh --long   # also run vendor long self-test (slow)
set -euo pipefail
DIAG_ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=/diag/lib/common.sh
. "${DIAG_ROOT}/lib/common.sh"

DO_LONG=0
for arg in "$@"; do
  case "$arg" in
    --long|-l) DO_LONG=1 ;;
    -h|--help)
      echo "Usage: sudo $0 [--long]"
      exit 0
      ;;
  esac
done
if [ "${SNIPEOS_DIAG_SMART_LONG:-0}" = "1" ]; then
  DO_LONG=1
fi

wait_smart_long() {
  local dev="$1" n=0 cap=43200
  sleep 15
  while [ "$n" -lt "$cap" ]; do
    if smartctl -c "$dev" 2>/dev/null | grep -qiE 'in progress|% remaining|remaining\.'; then
      log "SMART long still running on $dev (${n}s)…"
      sleep 60
      n=$((n + 60))
      continue
    fi
    return 0
  done
  log "WARNING: SMART long on $dev still running after ${cap}s — logging status"
}

main() {
  require_root
  resolve_report_user
  if [ "$DO_LONG" -eq 1 ]; then
    confirm_or_yes "SnipeOS /diag disk SMART (+ LONG self-test — can take hours)"
  else
    confirm_or_yes "SnipeOS /diag disk SMART health"
  fi
  open_report "disk"

  section "Block devices"
  run_to_report lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,MODEL,SERIAL,ROTA,DISC-GRAN,STATE
  run_to_report df -hT

  if ! command -v smartctl >/dev/null 2>&1; then
    section "SMART"
    rpt "smartctl missing on this image — skipped"
    finish_report
    exit 0
  fi

  local dev
  for dev in /dev/sd? /dev/nvme?n1 /dev/vd? /dev/mmcblk?; do
    [ -b "$dev" ] || continue
    section "SMART $dev"
    smartctl -i "$dev" >>"$REPORT" 2>&1 || true
    smartctl -H "$dev" >>"$REPORT" 2>&1 || true
    smartctl -A "$dev" >>"$REPORT" 2>&1 || true
    if [ "$DO_LONG" -eq 1 ]; then
      if smartctl -c "$dev" 2>/dev/null | grep -qiE 'Self-test|self.?test'; then
        rpt "Starting long/extended self-test…"
        smartctl -t long "$dev" >>"$REPORT" 2>&1 || true
        wait_smart_long "$dev"
        smartctl -l selftest "$dev" >>"$REPORT" 2>&1 || true
        smartctl -H "$dev" >>"$REPORT" 2>&1 || true
      else
        rpt "(no SMART self-test capability advertised)"
      fi
    fi
    if command -v hdparm >/dev/null 2>&1 && echo "$dev" | grep -q '/dev/sd'; then
      hdparm -I "$dev" >>"$REPORT" 2>&1 || true
    fi
    rpt_blank
  done

  finish_report
}

main "$@"
