#!/bin/sh
# Build Architecture:all snipeos-branding for SnipeOS 11 PPC BE.
set -e
ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
SRC="$ROOT/shared-master/deb-source-snipeos11-ppc-be/snipeos-branding"
OUTDIR="$ROOT/ppc64-SnipeOS11-BE/packages"
mkdir -p "$OUTDIR" "$ROOT/powerpc-SnipeOS11-BE/packages"

if command -v dpkg-buildpackage >/dev/null 2>&1 && dpkg-checkbuilddeps "$SRC/debian/control" 2>/dev/null; then
  ( cd "$SRC" && dpkg-buildpackage -us -uc -b )
  DEB=$(ls -1 "$ROOT/shared-master/deb-source-snipeos11-ppc-be"/snipeos-branding_*_all.deb | tail -n 1)
else
  echo "debhelper not available on this host; building inside debian:bookworm"
  docker run --rm \
    -v "$ROOT/shared-master:/src" \
    -w /src/deb-source-snipeos11-ppc-be/snipeos-branding \
    debian:bookworm \
    bash -lc 'apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y debhelper dpkg-dev fakeroot && dpkg-buildpackage -us -uc -b'
  DEB=$(ls -1 "$ROOT/shared-master/deb-source-snipeos11-ppc-be"/snipeos-branding_*_all.deb | tail -n 1)
fi

cp -f "$DEB" "$OUTDIR/"
cp -f "$DEB" "$ROOT/powerpc-SnipeOS11-BE/packages/"
echo "built $DEB"
