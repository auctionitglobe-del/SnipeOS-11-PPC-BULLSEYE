#!/bin/sh
# Dump every StatusNotifierItem's IconName/IconPixmap so we can see exactly
# what the tray hosts are sending (name -> theme lookup, or raw pixels).
OUT="${XDG_DESKTOP_DIR:-$HOME/Desktop}/SnipeOS-tray-icons-$(date +%Y%m%d-%H%M%S).txt"
{
  echo "=== SNI registered items ==="
  dbus-send --session --print-reply \
    --dest=org.kde.StatusNotifierWatcher /StatusNotifierWatcher \
    org.freedesktop.DBus.Properties.Get \
    string:org.kde.StatusNotifierWatcher string:RegisteredStatusNotifierItems 2>&1
  echo
  for item in $(dbus-send --session --print-reply \
      --dest=org.kde.StatusNotifierWatcher /StatusNotifierWatcher \
      org.freedesktop.DBus.Properties.Get \
      string:org.kde.StatusNotifierWatcher string:RegisteredStatusNotifierItems 2>/dev/null \
      | sed -n 's/.*"\(:[0-9.]*[^"]*\)".*/\1/p'); do
    dest="${item%%/*}"
    echo "=== $item ==="
    for prop in Id Title IconName IconThemePath AttentionIconName OverlayIconName Status; do
      echo "--- $prop"
      dbus-send --session --print-reply --dest="$dest" /StatusNotifierItem \
        org.freedesktop.DBus.Properties.Get \
        string:org.kde.StatusNotifierItem string:"$prop" 2>&1
    done
    echo "--- IconPixmap (pixel data means theme cannot help)"
    dbus-send --session --print-reply --dest="$dest" /StatusNotifierItem \
      org.freedesktop.DBus.Properties.Get \
      string:org.kde.StatusNotifierItem string:IconPixmap 2>&1 | head -15
    echo
  done
  echo "=== panel plugins ==="
  grep -h '^plugins=' /etc/xdg/lxqt/panel.conf "$HOME/.config/lxqt/panel.conf" 2>/dev/null
  echo
  echo "=== tray/SNI host processes ==="
  ps -ef | grep -iE 'notification|nm-tray|network|powermanag|blueman|status' | grep -v grep
} >"$OUT" 2>&1
echo "Wrote $OUT"
