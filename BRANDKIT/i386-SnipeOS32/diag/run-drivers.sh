#!/bin/bash
# Offline driver / GPU / module dump — live-safe.
# Usage: sudo /diag/run-drivers.sh
set -euo pipefail
DIAG_ROOT="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=/diag/lib/common.sh
. "${DIAG_ROOT}/lib/common.sh"

main() {
  require_root
  resolve_report_user
  confirm_or_yes "SnipeOS /diag drivers report"
  open_report "drivers"

  section "PCI + kernel drivers"
  local line drv
  while IFS= read -r line; do
    echo "$line" >>"$REPORT"
    if echo "$line" | grep -q 'Kernel driver in use:'; then
      drv="$(echo "$line" | awk -F: '{print $2}' | tr -d ' ')"
      echo "    → classified as: $(classify_module "$drv")" >>"$REPORT"
    fi
  done < <(lspci -nnk 2>/dev/null || true)
  rpt_blank

  section "USB"
  run_to_report lsusb -v || run_to_report lsusb || true

  section "DKMS / modules"
  command -v dkms >/dev/null 2>&1 && run_to_report dkms status || rpt "(dkms not present)"
  run_to_report lsmod

  section "GPU / display"
  if command -v nvidia-smi >/dev/null 2>&1; then
    run_to_report nvidia-smi
  else
    rpt "(nvidia-smi not present)"
  fi
  command -v glxinfo >/dev/null 2>&1 && run_to_report glxinfo -B || rpt "(glxinfo not present)"
  command -v vulkaninfo >/dev/null 2>&1 && run_to_report vulkaninfo --summary || true
  run_to_report cat /var/log/Xorg.0.log || true
  [ -f /home/"$RPT_USER"/.local/share/xorg/Xorg.0.log ] && \
    run_to_report tail -n 200 /home/"$RPT_USER"/.local/share/xorg/Xorg.0.log || true

  section "Firmware / kernel messages (GPU / wifi / usb)"
  dmesg -T 2>/dev/null | grep -iE 'firmware|i915|amdgpu|nvidia|nouveau|wifi|wlan|ath|iwlwifi|brcm|usb|xhci|NVRM' | tail -n 300 >>"$REPORT" || true

  finish_report
}

main "$@"
