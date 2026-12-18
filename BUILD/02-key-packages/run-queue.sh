#!/bin/bash
# Run key-package compile queue inside existing BE Ports chroot (Docker).
# usage: run-queue.sh [ppc64|powerpc] [pkg|all-small]
# Reuses image/volume from 01-graphics-stack.
set -euo pipefail

ARCH="${1:-ppc64}"
SEL="${2:-all-small}"
case "$ARCH" in powerpc|ppc64) ;; *) echo "BE only" >&2; exit 2 ;; esac

ROOT="$(cd "$(dirname "$0")" && pwd)"
GFX="$(cd "$ROOT/../01-graphics-stack" && pwd)"
IMG="snipeos-ppc-be-builder:bookworm"
CHROOT_VOL="snipeos-ppc-be-chroots"
LOGDIR="$ROOT/logs"
mkdir -p "$LOGDIR" "$ROOT/out/$ARCH"

D() { sg docker -c "$*"; }

# Ensure binfmt (best-effort)
D docker run --rm --privileged aptman/qus -s -- -p ppc64 >/dev/null 2>&1 || true

run_gfx() {
  local pkg="$1"
  echo "=== GFX $pkg $ARCH ===" | tee -a "$LOGDIR/queue.log"
  ( cd "$GFX" && ./docker/build-be.sh "$ARCH" "$pkg" ) 2>&1 | tee "$LOGDIR/gfx-${pkg}-${ARCH}.log"
}

run_key() {
  local label="$1" dsc="$2"
  echo "=== KEY $label $ARCH ===" | tee -a "$LOGDIR/queue.log"
  D docker run --rm --privileged \
    -e TARGET_BE_ARCH="$ARCH" \
    -e PKG="generic" \
    -e GENERIC_LABEL="$label" \
    -e GENERIC_DSC="/work/sources/$(basename "$dsc")" \
    -e DEB_BUILD_OPTIONS="${DEB_BUILD_OPTIONS:-nocheck parallel=2}" \
    -v "$ROOT/sources:/work/sources:ro" \
    -v "$GFX/patches:/work/patches:ro" \
    -v "$ROOT/out:/work/out" \
    -v "$CHROOT_VOL:/chroots" \
    -v "$ROOT/docker/build-generic.sh:/usr/local/bin/build-generic.sh:ro" \
    --entrypoint /usr/local/bin/build-generic.sh \
    "$IMG" 2>&1 | tee "$LOGDIR/key-${label}-${ARCH}.log"
}

case "$SEL" in
  video-intel) run_gfx video-intel ;;
  video-vmware) run_gfx video-vmware ;;
  libdrm) run_gfx libdrm ;;
  bash) run_key bash bash_5.1-2.dsc ;;
  coreutils) run_key coreutils coreutils_8.32-4.dsc ;;
  zenity) run_key zenity zenity_3.32.0-6.dsc ;;
  ayatana-ido) run_key ayatana-ido ayatana-ido_0.8.2-1.dsc ;;
  lxqt-qtplugin) run_key lxqt-qtplugin lxqt-qtplugin_0.16.0-1.dsc ;;
  mokutil) run_key mokutil "mokutil_0.3.0+1538710437.fb6250f-1.dsc" ;;
  shim) run_key shim shim_15.4-7.dsc ;;
  all-small)
    run_gfx video-intel
    run_gfx video-vmware
    run_gfx libdrm
    run_key bash bash_5.1-2.dsc
    run_key coreutils coreutils_8.32-4.dsc
    run_key zenity zenity_3.32.0-6.dsc
    run_key ayatana-ido ayatana-ido_0.8.2-1.dsc
    run_key lxqt-qtplugin lxqt-qtplugin_0.16.0-1.dsc
    run_key mokutil "mokutil_0.3.0+1538710437.fb6250f-1.dsc"
    run_key shim shim_15.4-7.dsc
    ;;
  *)
    echo "unknown sel=$SEL" >&2; exit 2 ;;
esac

echo "=== queue slice done sel=$SEL arch=$ARCH ===" | tee -a "$LOGDIR/queue.log"
ls -lh "$ROOT/out/$ARCH" 2>/dev/null || true
ls -lh "$GFX/out/$ARCH" 2>/dev/null || true
