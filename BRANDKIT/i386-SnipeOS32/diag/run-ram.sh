#!/bin/bash
# Offline bounded RAM test — live-safe.
# Usage: sudo /diag/run-ram.sh
# Optional: SNIPEOS_DIAG_MEMTEST_MIB=512
set -euo pipefail
DIAG_ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=/diag/lib/common.sh
. "${DIAG_ROOT}/lib/common.sh"

main() {
  require_root
  resolve_report_user
  confirm_or_yes "SnipeOS /diag RAM test (online memtester slice)"
  open_report "ram"

  section "Memory snapshot"
  run_to_report free -h
  run_to_report cat /proc/meminfo
  command -v dmidecode >/dev/null 2>&1 && run_to_report dmidecode -t memory || true

  section "Online memtester"
  rpt "Full stick-level testing needs memtest86+ from GRUB overnight."
  rpt "This only stresses a slice of currently free RAM while the OS is up."
  rpt_blank

  if ! command -v memtester >/dev/null 2>&1; then
    rpt "memtester not on this image — skipped"
    finish_report
    exit 0
  fi

  local avail_mib use_mib
  avail_mib="$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo)"
  if [ "${SNIPEOS_DIAG_MEMTEST_MIB:-0}" -gt 0 ] 2>/dev/null; then
    use_mib="$SNIPEOS_DIAG_MEMTEST_MIB"
  else
    use_mib=$((avail_mib / 3))
    [ "$use_mib" -gt 2048 ] && use_mib=2048
    [ "$use_mib" -ge 256 ] || use_mib=256
  fi
  if [ "$avail_mib" -lt $((use_mib + 384)) ]; then
    rpt "Not enough free RAM (avail ${avail_mib} MiB) for ${use_mib} MiB test — skipped"
    finish_report
    exit 0
  fi

  rpt "Testing ${use_mib} MiB of ${avail_mib} MiB available, 1 loop"
  echo "\$ memtester ${use_mib}M 1" >>"$REPORT"
  memtester "${use_mib}M" 1 >>"$REPORT" 2>&1 || echo "(memtester exit $?)" >>"$REPORT"
  rpt_blank

  section "Recent MCE / memory errors (dmesg)"
  dmesg -T 2>/dev/null | grep -iE 'mce|Hardware Error|EDAC|memory error|Out of memory|oom' | tail -n 100 >>"$REPORT" || rpt "(none)"

  finish_report
}

main "$@"
