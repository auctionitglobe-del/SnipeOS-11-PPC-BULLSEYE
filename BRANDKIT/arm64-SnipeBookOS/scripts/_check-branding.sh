#!/usr/bin/env bash
set -euo pipefail
docker run --rm \
  -v snipebookos-willow-build:/build \
  -v "F:/Dropbox/SnipeOS/SnipeBookOS/vendor:/vendor:ro" \
  snipebookos-willow-build:trixie bash -lc '
dpkg-deb -c /vendor/snipeos-branding_0.2.0_all.deb | grep -iE "lightdm|lxqt|wallpaper|background|desktop|gtk" | head -50
echo "--- soffice ---"
ls /build/rootfs/opt/SnipeOffice/program/soffice* 2>/dev/null | head
find /build/rootfs/opt/SnipeOffice -name "*.desktop" 2>/dev/null | head
echo "--- icon theme ---"
ls /build/rootfs/usr/share/icons/ai.storyteller* 2>/dev/null | head
ls /build/rootfs/usr/share/icons/hicolor/*/apps/ai.storyteller* 2>/dev/null | head
echo "--- lxqt panel config ---"
ls /build/rootfs/etc/xdg/lxqt/ 2>/dev/null
cat /build/rootfs/etc/xdg/lxqt/panel.conf 2>/dev/null | head -40 || true
'
