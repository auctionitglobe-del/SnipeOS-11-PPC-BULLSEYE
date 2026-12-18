#!/bin/bash
# Host wrapper: register BE binfmt, build image, run builder.
# usage: build-be.sh powerpc|ppc64 [PKG]
# PKG default: wacom  (first build)
set -euo pipefail

ARCH="${1:?usage: build-be.sh powerpc|ppc64 [wacom|libdrm|video-intel|video-vmware|all|setup-only]}"
PKG="${2:-wacom}"

case "$ARCH" in
  powerpc|ppc64) ;;
  *) echo "refusing arch=$ARCH (BE powerpc/ppc64 only)" >&2; exit 2 ;;
esac

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
IMG="snipeos-ppc-be-builder:bookworm"
CHROOT_VOL="snipeos-ppc-be-chroots"

# Always go through sg docker so Cursor/agent shells work after usermod
D() { sg docker -c "$*"; }

echo "=== host qemu + ports keyring ==="
if ! command -v qemu-ppc64-static >/dev/null 2>&1 || ! dpkg -s debian-ports-archive-keyring >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y qemu-user-static binfmt-support debian-ports-archive-keyring debootstrap
fi

echo "=== register QEMU binfmt for BE ppc / ppc64 (not ppc64le) ==="
D docker run --rm --privileged aptman/qus -s -- -p ppc || true
D docker run --rm --privileged aptman/qus -s -- -p ppc64 || true
ls -la /proc/sys/fs/binfmt_misc 2>/dev/null | head -20 || true
grep -l ppc /proc/sys/fs/binfmt_misc/* 2>/dev/null | head -10 || true

echo "=== build builder image ==="
D docker build -t "$IMG" -f "$ROOT/docker/Dockerfile.be-builder" "$ROOT/docker"

echo "=== ensure chroot volume ==="
D docker volume create "$CHROOT_VOL" >/dev/null || true

echo "=== run builder arch=$ARCH pkg=$PKG ==="
D docker run --rm --privileged \
  -e TARGET_BE_ARCH="$ARCH" \
  -e PKG="$PKG" \
  -e DEB_BUILD_OPTIONS="${DEB_BUILD_OPTIONS:-nocheck parallel=2}" \
  -v "$ROOT/sources:/work/sources:ro" \
  -v "$ROOT/patches:/work/patches:ro" \
  -v "$ROOT/out:/work/out" \
  -v "$CHROOT_VOL:/chroots" \
  "$IMG"

echo "=== host out/$ARCH ==="
ls -lh "$ROOT/out/$ARCH" 2>/dev/null || echo "(empty)"
