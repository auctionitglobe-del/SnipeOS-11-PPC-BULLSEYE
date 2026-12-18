#!/bin/bash
# Create/update a Debian Ports sid chroot for BE powerpc or ppc64.
set -euo pipefail

ARCH="${1:?usage: setup-chroot.sh powerpc|ppc64}"
case "$ARCH" in
  powerpc|ppc64) ;;
  ppc64el|ppc64le)
    echo "REFUSING little-endian $ARCH" >&2
    exit 2
    ;;
  *) echo "unsupported $ARCH" >&2; exit 2 ;;
esac

CHROOT="/chroots/$ARCH"
MIRROR="${PORTS_MIRROR:-http://ftp.ports.debian.org/debian-ports}"
STAMP="$CHROOT/.snipeos-ready"

if [[ -f "$STAMP" ]]; then
  echo "chroot $ARCH already ready ($STAMP)"
  exit 0
fi

bootstrap_fresh() {
  echo "=== debootstrap foreign $ARCH from $MIRROR (minbase) ==="
  mkdir -p "$CHROOT"
  debootstrap --foreign --arch="$ARCH" \
    --keyring=/usr/share/keyrings/debian-ports-archive-keyring.gpg \
    --variant=minbase \
    --exclude=libnet-ssleay-perl,libio-socket-ssl-perl \
    --include=ca-certificates,apt-utils \
    sid "$CHROOT" "$MIRROR"

  echo "=== install qemu static into chroot ==="
  mkdir -p "$CHROOT/usr/bin"
  if [[ "$ARCH" == powerpc ]]; then
    cp -a /usr/bin/qemu-ppc-static "$CHROOT/usr/bin/"
  else
    cp -a /usr/bin/qemu-ppc64-static "$CHROOT/usr/bin/"
  fi

  echo "=== second-stage under QEMU ($ARCH) ==="
  set +e
  chroot "$CHROOT" /debootstrap/debootstrap --second-stage
  rc=$?
  set -e
  if [[ $rc -ne 0 ]]; then
    echo "second-stage returned $rc — dpkg --configure -a recovery"
    chroot "$CHROOT" bash -lc 'dpkg --configure -a || true; apt-get -f install -y || true'
  fi
}

# Reuse a half-built chroot that already has a shell
if [[ -x "$CHROOT/bin/sh" || -x "$CHROOT/usr/bin/bash" ]]; then
  echo "reusing existing $ARCH chroot tree (no stamp yet)"
  mkdir -p "$CHROOT/usr/bin"
  if [[ "$ARCH" == powerpc ]]; then
    cp -a /usr/bin/qemu-ppc-static "$CHROOT/usr/bin/" 2>/dev/null || true
  else
    cp -a /usr/bin/qemu-ppc64-static "$CHROOT/usr/bin/" 2>/dev/null || true
  fi
else
  rm -rf "$CHROOT"
  bootstrap_fresh
fi

if [[ ! -x "$CHROOT/bin/sh" && ! -x "$CHROOT/usr/bin/bash" ]]; then
  echo "FATAL: chroot has no shell" >&2
  exit 1
fi

# Ports apt + keyring (host bookworm keyring can lag Ports; seed then refresh)
mkdir -p "$CHROOT/usr/share/keyrings" "$CHROOT/etc/apt/trusted.gpg.d"
cp -a /usr/share/keyrings/debian-ports-archive-keyring.gpg \
  "$CHROOT/usr/share/keyrings/" 2>/dev/null || true
cp -a /usr/share/keyrings/debian-ports-archive-keyring.gpg \
  "$CHROOT/etc/apt/trusted.gpg.d/debian-ports-archive-keyring.gpg" 2>/dev/null || true

cat > "$CHROOT/etc/apt/sources.list" <<EOF
deb [signed-by=/usr/share/keyrings/debian-ports-archive-keyring.gpg] $MIRROR sid main
deb [signed-by=/usr/share/keyrings/debian-ports-archive-keyring.gpg] $MIRROR unreleased main
EOF

cp -L /etc/resolv.conf "$CHROOT/etc/resolv.conf" 2>/dev/null || \
  echo 'nameserver 1.1.1.1' > "$CHROOT/etc/resolv.conf"

echo "=== refresh debian-ports-archive-keyring inside chroot ==="
# Temporarily allow unsigned so we can pull the current keyring package
cat > "$CHROOT/etc/apt/sources.list" <<EOF
deb [trusted=yes] $MIRROR sid main
deb [trusted=yes] $MIRROR unreleased main
EOF

chroot "$CHROOT" bash -lc '
  set -e
  apt-get update
  apt-get install -y --no-install-recommends debian-ports-archive-keyring || true
'

# Lock sources back to signed-by once keyring is present
cat > "$CHROOT/etc/apt/sources.list" <<EOF
deb [signed-by=/usr/share/keyrings/debian-ports-archive-keyring.gpg] $MIRROR sid main
deb [signed-by=/usr/share/keyrings/debian-ports-archive-keyring.gpg] $MIRROR unreleased main
EOF
# Fallback if signed-by path missing
if [[ ! -f "$CHROOT/usr/share/keyrings/debian-ports-archive-keyring.gpg" ]]; then
  cat > "$CHROOT/etc/apt/sources.list" <<EOF
deb [trusted=yes] $MIRROR sid main
deb [trusted=yes] $MIRROR unreleased main
EOF
fi

echo "=== install build stack in chroot ==="
chroot "$CHROOT" bash -lc '
  set -e
  apt-get update
  apt-get install -y --no-install-recommends \
    build-essential fakeroot devscripts dpkg-dev debhelper quilt \
    pkg-config ca-certificates rsync
'

date -u +"ready %Y-%m-%dT%H:%M:%SZ arch=$ARCH" > "$STAMP"
chroot "$CHROOT" bash -lc 'dpkg --print-architecture; uname -m' | tee "$CHROOT/.snipeos-arch.txt"
echo "=== chroot $ARCH ready ==="
