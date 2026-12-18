#!/bin/bash
# Resume kodi packaging after successful link; fix dh_shlibdeps for era-forced libs.
set -euo pipefail
CHROOT=/chroots/ppc64
for m in proc sys dev; do
  mount --bind "/$m" "$CHROOT/$m" 2>/dev/null || true
done
mount --bind /dev/pts "$CHROOT/dev/pts" 2>/dev/null || true

cp -a /usr/local/bin/finish-kodi-inner.sh "$CHROOT/tmp/finish-kodi-inner.sh"
chroot "$CHROOT" bash /tmp/finish-kodi-inner.sh

mkdir -p /work/out
shopt -s nullglob
cp -av "$CHROOT"/build/kodi*.deb "$CHROOT"/build/libkodi*.deb /work/out/ 2>/dev/null || true
# debs land next to source tree (/build/)
cp -av "$CHROOT"/build/*.deb /work/out/ 2>/dev/null || true
echo '=== out ==='
ls -lh /work/out/kodi*.deb 2>/dev/null | grep -v dbgsym || true
