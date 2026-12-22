#!/bin/sh
# Tray icon lookup check: for each suspect icon name, report whether a file
# exists ANYWHERE in the icon themes, and what colour its SVG uses (baked
# light-grey glyphs on a light panel = the invisible-icon symptom).
OUT="${XDG_DESKTOP_DIR:-$HOME/Desktop}/SnipeOS-icons-$(date +%Y%m%d-%H%M%S).txt"
{
  echo "=== session icon config ==="
  grep -E 'icon_theme|icon_follow|style|theme' /etc/xdg/lxqt/lxqt.conf 2>/dev/null
  grep -E 'iconTheme|color' /etc/xdg/lxqt/panel.conf "$HOME/.config/lxqt/panel.conf" 2>/dev/null
  echo
  echo "=== suspect icon names -> file presence ==="
  for name in audio-volume-medium audio-volume-high audio-volume-low \
      notification notification-inactive bell indicator-messages \
      nm-signal-100 nm-device-wired network-wired network-wireless \
      system-dev-informations preferences-system-power \
      lxqt-notificationdo-nothing battery-good system-shutdown; do
    hit=$(find /usr/share/icons /usr/share/pixmaps -name "${name}.*" 2>/dev/null | head -3)
    if [ -n "$hit" ]; then
      echo "OK   $name"; echo "$hit" | sed 's/^/       /'
    else
      echo "MISS $name  (no file anywhere)"
    fi
  done
  echo
  echo "=== baked glyph colours (the #dfdfdf light-on-light test) ==="
  for f in $(find /usr/share/icons/Papirus /usr/share/icons/hicolor \
        -name 'audio-volume-medium*' -o -name 'notification*.svg' \
        -o -name 'nm-signal-100*' 2>/dev/null | head -15); do
    cols=$(grep -oE '#[0-9a-fA-F]{6}|currentColor' "$f" 2>/dev/null | sort -u | tr '\n' ' ')
    echo "$f : ${cols:-no-colour-info}"
  done
  echo
  echo "=== SNI icon data (what the hosts actually send) ==="
  /diag/tray-icons.sh 2>/dev/null && echo "(tray-icons.sh report also on Desktop)"
} >"$OUT" 2>&1
echo "Wrote $OUT"
