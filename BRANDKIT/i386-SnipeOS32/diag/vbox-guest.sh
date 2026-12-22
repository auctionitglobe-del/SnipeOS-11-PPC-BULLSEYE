#!/bin/sh
# VirtualBox guest-integration check: module, device, perms, client, host link.
OUT="${XDG_DESKTOP_DIR:-$HOME/Desktop}/SnipeOS-vbox-$(date +%Y%m%d-%H%M%S).txt"
{
  echo "=== kernel modules ==="
  lsmod | grep -i vbox || echo "NO vbox modules loaded"
  echo
  echo "=== device nodes ==="
  ls -l /dev/vboxguest /dev/vboxuser 2>&1
  echo
  echo "=== udev rule ==="
  cat /etc/udev/rules.d/60-vboxguest.rules 2>&1 || echo "rule MISSING"
  echo
  echo "=== client processes ==="
  ps -ef | grep -i vbox | grep -v grep || echo "VBoxClient NOT running"
  echo
  echo "=== autostart entry ==="
  cat /etc/xdg/autostart/vboxclient.desktop 2>&1
  ls -l "$HOME/.config/autostart/" 2>/dev/null | grep -i vbox
  echo
  echo "=== host handshake (VBoxService heartbeat) ==="
  VBoxService --version 2>&1 | head -3
  echo
  echo "=== manual client test (clipboard) ==="
  timeout 5 VBoxClient --clipboard -d 2>&1 | head -20 || true
  echo
  echo "=== X session type ==="
  echo "XDG_SESSION_TYPE=${XDG_SESSION_TYPE:-unset}  DISPLAY=${DISPLAY:-unset}"
  echo
  echo "=== xsession errors (vbox lines) ==="
  grep -i vbox "$HOME/.xsession-errors" 2>/dev/null | tail -20 || echo none
} >"$OUT" 2>&1
echo "Wrote $OUT"
