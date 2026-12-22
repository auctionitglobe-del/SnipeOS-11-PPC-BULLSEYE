#!/bin/bash
# Offline full diagnostic dump — safe on live ISO (no apt).
# Usage: sudo /diag/run-full.sh
set -euo pipefail
DIAG_ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=/diag/lib/common.sh
. "${DIAG_ROOT}/lib/common.sh"

collect_quick() {
  section "Quick check"
  if command -v fastfetch >/dev/null 2>&1; then
    run_to_report fastfetch
  elif command -v neofetch >/dev/null 2>&1; then
    run_to_report neofetch --stdout
  else
    run_to_report uname -a
    run_to_report hostnamectl || true
  fi
  if command -v inxi >/dev/null 2>&1; then
    run_to_report inxi -Fxxxz
  else
    run_to_report cat /etc/os-release
    run_to_report lsb_release -a || true
  fi
}

collect_hardware() {
  section "Hardware"
  run_to_report lscpu
  run_to_report cat /proc/meminfo
  run_to_report free -h
  command -v dmidecode >/dev/null 2>&1 && run_to_report dmidecode -t bios -t system -t baseboard -t processor -t memory || true
  command -v lshw >/dev/null 2>&1 && run_to_report lshw -short || true
  run_to_report lspci -nnvv
  run_to_report lsusb || true
  run_to_report lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,MODEL,SERIAL,ROTA,STATE
  run_to_report df -hT
  run_to_report cat /proc/swaps
}

collect_drivers() {
  section "Drivers (stock vs proprietary)"
  local line drv
  while IFS= read -r line; do
    echo "$line" >>"$REPORT"
    if echo "$line" | grep -q 'Kernel driver in use:'; then
      drv="$(echo "$line" | awk -F: '{print $2}' | tr -d ' ')"
      echo "    → classified as: $(classify_module "$drv")" >>"$REPORT"
    fi
  done < <(lspci -nnk 2>/dev/null || true)
  rpt_blank
  command -v dkms >/dev/null 2>&1 && run_to_report dkms status || rpt "(dkms not present)"
  run_to_report lsmod
  if command -v nvidia-smi >/dev/null 2>&1; then
    run_to_report nvidia-smi
  else
    rpt "(nvidia-smi not present)"
  fi
  command -v glxinfo >/dev/null 2>&1 && run_to_report glxinfo -B || rpt "(glxinfo not present)"
  command -v vulkaninfo >/dev/null 2>&1 && run_to_report vulkaninfo --summary || true
}

collect_freeze() {
  section "Freeze / hang signals"
  run_to_report uptime
  run_to_report vmstat 1 5 || true
  echo "\$ ps aux --sort=-%mem | head -n 25" >>"$REPORT"
  ps aux --sort=-%mem | head -n 25 >>"$REPORT" 2>&1 || true
  echo >>"$REPORT"
  echo "\$ ps aux --sort=-%cpu | head -n 25" >>"$REPORT"
  ps aux --sort=-%cpu | head -n 25 >>"$REPORT" 2>&1 || true
  echo >>"$REPORT"
  dmesg -T 2>/dev/null | grep -iE 'oom|killed process|hung_task|blocked for more|i915|amdgpu|nvidia|gpu hang|reset|NVRM|I/O error|thermal|mce|Hardware Error' | tail -n 200 >>"$REPORT" || rpt "(no matching dmesg lines)"
  rpt_blank
  run_to_report systemctl --failed --no-pager || true
  echo "DISPLAY=${DISPLAY:-unset}  WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-unset}  XDG_SESSION_TYPE=${XDG_SESSION_TYPE:-unset}" >>"$REPORT"
  for f in /var/log/Xorg.0.log /home/"$RPT_USER"/.local/share/xorg/Xorg.0.log /var/log/sddm.log; do
    [ -f "$f" ] || continue
    echo "FILE $f (EE/WW tail):" >>"$REPORT"
    grep -E '\(EE\)|\(WW\)|error|fail' "$f" 2>/dev/null | tail -n 80 >>"$REPORT" || true
    echo >>"$REPORT"
  done
  command -v sensors >/dev/null 2>&1 && run_to_report sensors || true
}

collect_journal() {
  section "Last 12 hours of system logs"
  local tmp bytes
  tmp="$(mktemp)"
  if command -v journalctl >/dev/null 2>&1; then
    journalctl --since "12 hours ago" --no-pager -o short-iso >"$tmp" 2>&1 || true
  else
    echo "(journalctl missing)" >"$tmp"
  fi
  bytes="$(wc -c <"$tmp" | tr -d ' ')"
  rpt "journal size: ${bytes} bytes"
  if [ "${bytes:-0}" -gt 8000000 ]; then
    local side="/var/log/snipeos/SnipeOS-diag-journal-$(date '+%Y-%m-%d_%H%M%S').txt"
    mv -f "$tmp" "$side"
    rpt "Full journal: $side"
    rpt "Last 400 lines inline:"
    tail -n 400 "$side" >>"$REPORT"
  else
    cat "$tmp" >>"$REPORT"
    rm -f "$tmp"
  fi
  rpt_blank
}

collect_clam_offline() {
  section "ClamAV (offline — only if already present)"
  if ! command -v clamscan >/dev/null 2>&1; then
    rpt "clamscan not on this image — skipped (no apt install from /diag)"
    return
  fi
  rpt "Using existing signatures only (no freshclam — air-gap safe)."
  local tmp
  tmp="$(mktemp /tmp/snipeos-diag-clam.XXXXXX)"
  clamscan -r --stdout \
    "$RPT_HOME" /tmp /var/tmp /dev/shm /opt /usr/local \
    >"$tmp" 2>&1 || true
  grep -E ': FOUND$|: ERROR$' "$tmp" >>"$REPORT" 2>/dev/null || rpt "(no FOUND/ERROR lines)"
  rpt_blank
  grep -A 20 '^----------- SCAN SUMMARY -----------' "$tmp" >>"$REPORT" 2>/dev/null || tail -n 20 "$tmp" >>"$REPORT" || true
  rm -f "$tmp"
}

collect_disk_health() {
  section "Disk SMART health (inventory — not long self-test)"
  rpt "For extended self-test: sudo /diag/run-disk.sh --long"
  if ! command -v smartctl >/dev/null 2>&1; then
    rpt "smartctl missing — skipped"
    return
  fi
  local dev
  for dev in /dev/sd? /dev/nvme?n1 /dev/vd? /dev/mmcblk?; do
    [ -b "$dev" ] || continue
    echo "----- $dev -----" >>"$REPORT"
    smartctl -i "$dev" >>"$REPORT" 2>&1 || true
    smartctl -H "$dev" >>"$REPORT" 2>&1 || true
    smartctl -A "$dev" >>"$REPORT" 2>&1 || true
    echo >>"$REPORT"
  done
}

collect_ram_slice() {
  section "Memory test (bounded online memtester)"
  if ! command -v memtester >/dev/null 2>&1; then
    rpt "memtester not on this image — skipped"
    rpt "Use GRUB memtest86+ overnight for a full stick test."
    return
  fi
  local avail_mib use_mib
  avail_mib="$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo)"
  if [ "${SNIPEOS_DIAG_MEMTEST_MIB:-0}" -gt 0 ] 2>/dev/null; then
    use_mib="$SNIPEOS_DIAG_MEMTEST_MIB"
  else
    use_mib=$((avail_mib / 4))
    [ "$use_mib" -gt 1024 ] && use_mib=1024
    [ "$use_mib" -ge 256 ] || use_mib=256
  fi
  if [ "$avail_mib" -lt $((use_mib + 384)) ]; then
    rpt "Not enough free RAM (avail ${avail_mib} MiB) for ${use_mib} MiB test — skipped"
    return
  fi
  rpt "Testing ${use_mib} MiB (avail ${avail_mib} MiB), 1 loop"
  echo "\$ memtester ${use_mib}M 1" >>"$REPORT"
  memtester "${use_mib}M" 1 >>"$REPORT" 2>&1 || echo "(memtester exit $?)" >>"$REPORT"
  rpt_blank
}

main() {
  require_root
  resolve_report_user
  confirm_or_yes "SnipeOS /diag full report (live-safe)"
  open_report "full"
  collect_quick
  collect_hardware
  collect_drivers
  collect_freeze
  collect_journal
  collect_clam_offline
  collect_disk_health
  collect_ram_slice
  finish_report
}

main "$@"
