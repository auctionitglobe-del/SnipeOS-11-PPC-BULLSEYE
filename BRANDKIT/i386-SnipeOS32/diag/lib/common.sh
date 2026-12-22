# Shared helpers for /diag/*.sh — source only, do not run.
# shellcheck shell=bash

set -euo pipefail

log() { printf '%s\n' "$*" >&2; }

is_live_session() {
  if grep -Eq 'boot=live|boot=casper|layerfs-path=' /proc/cmdline 2>/dev/null; then
    return 0
  fi
  if [ -d /run/live ] || [ -d /lib/live/mount ] || [ -e /run/live/medium ]; then
    return 0
  fi
  if [ -d /cow ] && { [ -e /cdrom/casper ] || [ -e /cdrom/live ]; }; then
    return 0
  fi
  return 1
}

resolve_report_user() {
  if [ -n "${SUDO_USER:-}" ] && [ "${SUDO_USER}" != "root" ]; then
    RPT_USER="$SUDO_USER"
  elif [ -n "${USER:-}" ] && [ "$USER" != "root" ]; then
    RPT_USER="$USER"
  else
    # Live ISO default user
    if id -u snipe >/dev/null 2>&1; then
      RPT_USER=snipe
    else
      RPT_USER="$(getent passwd 1000 2>/dev/null | cut -d: -f1 || true)"
      RPT_USER="${RPT_USER:-root}"
    fi
  fi
  RPT_HOME="$(getent passwd "$RPT_USER" | cut -d: -f6)"
  RPT_UID="$(id -u "$RPT_USER")"
  RPT_GID="$(id -g "$RPT_USER")"
  if [ -d "${RPT_HOME}/Desktop" ]; then
    DESKTOP="${RPT_HOME}/Desktop"
  elif [ -d "${RPT_HOME}/Área de Trabalho" ]; then
    DESKTOP="${RPT_HOME}/Área de Trabalho"
  else
    DESKTOP="$RPT_HOME"
    mkdir -p "$DESKTOP"
  fi
}

open_report() {
  local kind="$1"
  local stamp
  stamp="$(date '+%Y-%m-%d_%H%M%S')"
  REPORT_NAME="SnipeOS-diag-${kind}-${stamp}.txt"
  REPORT="${DESKTOP}/${REPORT_NAME}"
  REPORT_COPY="/var/log/snipeos/${REPORT_NAME}"
  mkdir -p /var/log/snipeos
  : >"$REPORT"
  {
    echo "SnipeOS 13D offline diagnostics — ${kind}"
    echo "Generated: $(date -R)"
    echo "Host:      $(hostname)"
    echo "User:      $RPT_USER"
    echo "Live:      $(is_live_session && echo yes || echo no)"
    echo "Report:    $REPORT"
    echo "Copy:      $REPORT_COPY"
    echo
    echo "Offline toolkit: /diag (no network required)."
    echo "NO WARRANTY — diagnostic dump only."
    echo
  } >>"$REPORT"
  chown "${RPT_UID}:${RPT_GID}" "$REPORT" 2>/dev/null || true
}

rpt() { printf '%s\n' "$*" >>"$REPORT"; }
rpt_blank() { echo >>"$REPORT"; }

section() {
  {
    echo
    echo "========================================================================"
    echo "  $*"
    echo "========================================================================"
    echo
  } >>"$REPORT"
  log "==> $*"
}

run_to_report() {
  echo "\$ $*" >>"$REPORT"
  "$@" >>"$REPORT" 2>&1 || echo "(exit $? — captured anyway)" >>"$REPORT"
  echo >>"$REPORT"
}

finish_report() {
  section "END — what to do"
  rpt "Attach this Desktop file when asking for help:"
  rpt "  $REPORT"
  rpt "Log copy:"
  rpt "  $REPORT_COPY"
  rpt_blank
  cp -a "$REPORT" "$REPORT_COPY" 2>/dev/null || true
  chown "${RPT_UID}:${RPT_GID}" "$REPORT" "$REPORT_COPY" 2>/dev/null || true
  log "Report written: $REPORT"
}

confirm_or_yes() {
  local title="$1"
  if [ "${SNIPEOS_DIAG_YES:-0}" = "1" ]; then
    log "==> SNIPEOS_DIAG_YES=1 — skipping confirmation"
    return 0
  fi
  echo >&2
  echo "========================================================================" >&2
  echo "  $title" >&2
  echo "========================================================================" >&2
  if is_live_session; then
    echo "  Live session detected — OK. No apt installs will run." >&2
  fi
  echo "  Report will be written to your Desktop." >&2
  echo "========================================================================" >&2
  if [ ! -t 0 ]; then
    log "No TTY. Re-run interactively, or: sudo SNIPEOS_DIAG_YES=1 $0"
    exit 1
  fi
  printf 'Type YES (all caps) to continue: ' >&2
  local answer=""
  IFS= read -r answer
  if [ "$answer" != "YES" ]; then
    log "Aborted."
    exit 1
  fi
}

require_root() {
  if [ "$(id -u)" -ne 0 ]; then
    log "Run as root: sudo $0"
    exit 1
  fi
}

classify_module() {
  local m="$1"
  case "$m" in
    nvidia*|nvidia)
      echo "proprietary NVIDIA"
      ;;
    amdgpu|radeon|i915|xe|nouveau|virtio*|vmwgfx|bochs*|qxl|vboxvideo|hyperv_fb)
      echo "in-tree / stock DRM"
      ;;
    wl|broadcom*|brcmfmac|brcmsmac)
      echo "Broadcom wireless (check firmware)"
      ;;
    *)
      echo "stock/other ($m)"
      ;;
  esac
}
