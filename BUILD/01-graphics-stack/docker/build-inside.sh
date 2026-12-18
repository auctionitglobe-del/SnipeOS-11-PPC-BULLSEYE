#!/bin/bash
# Build selected gap package(s) for TARGET_BE_ARCH inside Ports chroot.
# PKG=wacom|libdrm|video-intel|video-vmware|all
set -euo pipefail

ARCH="${TARGET_BE_ARCH:?set TARGET_BE_ARCH=powerpc|ppc64}"
PKG="${PKG:-wacom}"

case "$ARCH" in
  powerpc|ppc64) ;;
  ppc64el|ppc64le)
    echo "REFUSING little-endian arch $ARCH" >&2
    exit 2
    ;;
  *) echo "unsupported arch $ARCH" >&2; exit 2 ;;
esac

SRC_DIR=/work/sources
OUT_DIR=/work/out/$ARCH
PATCH_DIR=/work/patches
BUILD=/work/build
CHROOT=/chroots/$ARCH
mkdir -p "$OUT_DIR" "$BUILD"

echo "=== SnipeOS-PPC BE builder arch=$ARCH pkg=$PKG ==="
uname -m || true
ls /usr/bin/qemu-ppc*static 2>/dev/null || echo "(qemu static binaries listed at setup)"

/usr/local/bin/setup-chroot.sh "$ARCH"

widen_arch_in_tree() {
  local tree="$1"
  local which="$2"
  python3 - "$tree" "$which" <<'PY'
import re, sys
from pathlib import Path
tree, which = Path(sys.argv[1]), sys.argv[2]
control = tree / "debian" / "control"
if not control.exists():
    sys.exit(f"no debian/control under {tree}")
text = control.read_text()
if which == "libdrm-intel":
    old = "Package: libdrm-intel1\nArchitecture: amd64 i386 kfreebsd-amd64 kfreebsd-i386 hurd-i386 x32\n"
    new = "Package: libdrm-intel1\nArchitecture: amd64 i386 kfreebsd-amd64 kfreebsd-i386 hurd-i386 x32 powerpc ppc64\n"
    if old not in text:
        sys.exit(f"libdrm-intel arch line not found in {control}")
    control.write_text(text.replace(old, new, 1))
    # Also enable -Dintel=true in debian/rules (otherwise meson builds without libdrm_intel)
    rules = tree / "debian" / "rules"
    rtxt = rules.read_text()
    rold = "ifneq (,$(filter amd64 i386,$(DEB_HOST_ARCH_CPU)))"
    rnew = "ifneq (,$(filter amd64 i386 powerpc ppc64,$(DEB_HOST_ARCH_CPU)))"
    if rold not in rtxt:
        sys.exit(f"intel arch filter not found in {rules}")
    rules.write_text(rtxt.replace(rold, rnew, 1))
    print(f"enabled intel meson flag for BE in {rules}")
elif which == "video-intel":
    text2, n = re.subn(
        r"(?m)^Architecture: amd64 i386 kfreebsd-amd64 kfreebsd-i386 x32$",
        "Architecture: amd64 i386 kfreebsd-amd64 kfreebsd-i386 x32 powerpc ppc64",
        text, count=1)
    assert n == 1, n
    control.write_text(text2)
    # SNA fb assumes little-endian (LSBFirst); disable on BE PowerPC, keep UXA.
    rules = tree / "debian" / "rules"
    rtxt = rules.read_text()
    if "--enable-sna" not in rtxt:
        sys.exit(f"--enable-sna not found in {rules}")
    rules.write_text(rtxt.replace("--enable-sna", "--disable-sna", 1))
    print(f"disabled SNA (LSBFirst) for BE in {rules}")
    # Sid xorg renamed PixmapDirtyUpdate.slave_dst → secondary_dst,
    # PixmapRec.master_pixmap → primary_pixmap (bullseye driver vs sid headers).
    for path in tree.rglob("*.c"):
        t = path.read_text(errors="replace")
        n = t
        n = n.replace("slave_dst", "secondary_dst")
        n = n.replace("master_pixmap", "primary_pixmap")
        if n != t:
            path.write_text(n)
            print(f"patched xorg API renames in {path.relative_to(tree)}")
elif which == "video-vmware":
    text2, n = re.subn(
        r"(?m)^Architecture: any-amd64 any-i386$",
        "Architecture: any-amd64 any-i386 powerpc ppc64",
        text, count=1)
    assert n == 1, n
    # libxatracker-dev is x86/vmwgfx-gated on Ports; drop whole entry incl. arch qual
    # (naive libxatracker-dev-only sed left a bare [linux-any] that dpkg-source rejects)
    text2, n = re.subn(
        r"(?m)^[ \t]*libxatracker-dev[^\n]*,?\n",
        "",
        text2,
        count=1,
    )
    assert n == 1, f"libxatracker-dev line not removed ({n})"
    text2 = re.sub(r",\s*\n\s*\n", ",\n", text2)
    control.write_text(text2)
    print(f"dropped libxatracker-dev [linux-any] build-dep in {control}")
elif which == "wacom":
    pass
else:
    sys.exit(f"unknown widen {which}")
print(f"widened {which} in {control}")
PY
}

build_one() {
  local label="$1" dsc="$2" widen="$3"
  echo ""
  echo "######## BUILD $label for $ARCH ########"
  local work="$BUILD/$label-$ARCH"
  rm -rf "$work"
  mkdir -p "$work"
  dpkg-source -x "$dsc" "$work/src"
  if [[ -n "$widen" ]]; then
    widen_arch_in_tree "$work/src" "$widen"
  fi

  # Copy tree into chroot and build there (native under QEMU).
  local ctree="/build/$label"
  rm -rf "$CHROOT$ctree"
  mkdir -p "$CHROOT/build"
  rsync -a --delete "$work/src/" "$CHROOT$ctree/"

  # video-intel needs our WE-COMPILED libdrm-intel1.
  # - dpkg -i ONLY libdrm-intel1 (Depends: libdrm2 >= 2.4.104; sid 2.4.134 OK).
  #   Do NOT install our libdrm2 (that broke mesa).
  # - Stage libdrm-dev intel headers + libdrm_intel.pc under /opt for compile.
  local pkg_config_extra=""
  local ld_library_extra=""
  if [[ "$label" == "video-intel" ]] && ls "$OUT_DIR"/libdrm-intel1_*.deb >/dev/null 2>&1; then
    echo "dpkg -i local libdrm-intel1 (runtime) + stage headers/pc under /opt"
    cp "$OUT_DIR"/libdrm-intel1_*.deb "$CHROOT/tmp/"
    chroot "$CHROOT" bash -lc 'dpkg -i /tmp/libdrm-intel1_*.deb || apt-get -f install -y' || true
    rm -rf "$CHROOT/opt/snipeos-libdrm"
    mkdir -p "$CHROOT/opt/snipeos-libdrm"
    for deb in "$OUT_DIR"/libdrm-intel1_*.deb "$OUT_DIR"/libdrm-dev_*.deb; do
      [[ -f "$deb" ]] || continue
      dpkg-deb -x "$deb" "$CHROOT/opt/snipeos-libdrm"
    done
    find "$CHROOT/opt/snipeos-libdrm" -path '*/pkgconfig/*' ! -name 'libdrm_intel.pc' -type f -delete
    # Runtime .so.N is in /usr via dpkg -i; add unversioned .so symlink so -ldrm_intel
    # resolves there (shlibdeps must see a dpkg-owned path, not /opt).
    chroot "$CHROOT" bash -lc '
      set -e
      libdir=/usr/lib/powerpc64-linux-gnu
      if [[ -e $libdir/libdrm_intel.so.1 && ! -e $libdir/libdrm_intel.so ]]; then
        ln -sfn libdrm_intel.so.1 $libdir/libdrm_intel.so
        echo "video-intel: created $libdir/libdrm_intel.so -> libdrm_intel.so.1"
      fi
      ls -l $libdir/libdrm_intel* || true
    '
    # Rewrite .pc libdir to /usr so Libs.private/-L stay on the packaged path
    pc="$CHROOT/opt/snipeos-libdrm/usr/lib/powerpc64-linux-gnu/pkgconfig/libdrm_intel.pc"
    if [[ -f "$pc" ]]; then
      sed -i 's|^libdir=.*|libdir=/usr/lib/powerpc64-linux-gnu|' "$pc"
      sed -i 's|^prefix=.*|prefix=/usr|' "$pc" || true
    fi
    pkg_config_extra="/opt/snipeos-libdrm/usr/lib/powerpc64-linux-gnu/pkgconfig"
    ld_library_extra="/usr/lib/powerpc64-linux-gnu"
    chroot "$CHROOT" bash -lc "PKG_CONFIG_PATH=$pkg_config_extra pkg-config --modversion libdrm_intel; pkg-config --libs libdrm_intel; dpkg -l libdrm-intel1 | tail -1" \
      || echo "WARN: libdrm-intel1 not ready"
  fi

  chroot "$CHROOT" bash -lc "
    set -e
    cd $ctree
    apt-get update
    apt-get install -y --no-install-recommends equivs devscripts

    # Install ONLY this package's build-deps (one at a time so one miss doesn't abort all)
    install_one() { apt-get install -y --no-install-recommends \"\$1\" || echo \"WARN: missing \$1\"; }
    case '$label' in
      wacom)
        for p in pkg-config libudev-dev xutils-dev xserver-xorg-dev \
                 libx11-dev libxi-dev libxrandr-dev libxinerama-dev; do
          install_one \$p
        done
        ;;
      libdrm)
        for p in meson pkg-config quilt xsltproc libx11-dev xutils-dev \
                 libudev-dev libpciaccess-dev python3-docutils valgrind; do
          install_one \$p
        done
        ;;
      video-intel)
        for p in pkg-config quilt xserver-xorg-dev x11proto-dev libx11-dev \
                 libdrm-dev libgl1-mesa-dev libpciaccess-dev libxvmc-dev \
                 libxext-dev libxfixes-dev libx11-xcb-dev libxcb-util0-dev \
                 libxcb-dri2-0-dev libudev-dev xutils-dev libpixman-1-dev \
                 libxinerama-dev libxrandr-dev libxdamage-dev libxcursor-dev \
                 libxtst-dev libxrender-dev libxss-dev valgrind; do
          install_one \$p
        done
        ;;
      video-vmware)
        for p in pkg-config quilt xserver-xorg-dev x11proto-dev xutils-dev \
                 libdrm-dev libudev-dev libxext-dev libx11-dev; do
          install_one \$p
        done
        # optional
        install_one libxatracker-dev
        ;;
    esac

    # Old bullseye-era sources often request dh compat <7; sid debhelper refuses that.
    if [[ -f debian/compat ]]; then
      compat=\$(cat debian/compat | tr -d '[:space:]')
      if [[ -n \"\$compat\" && \"\$compat\" -lt 10 ]]; then
        echo \"bumping debian/compat \$compat -> 10 for modern debhelper\"
        echo 10 > debian/compat
      fi
    fi
    # Ensure a parseable maintainer env for tooling
    export DEBFULLNAME='SnipeOS-PPC Builder'
    export DEBEMAIL='builder@snipeos.local'
    echo 'snipeos-ppc-builder' > /etc/hostname || true

    export DEB_BUILD_OPTIONS='${DEB_BUILD_OPTIONS:-nocheck parallel=2}'
    if [[ -n '$pkg_config_extra' ]]; then
      export PKG_CONFIG_PATH='$pkg_config_extra'\${PKG_CONFIG_PATH:+:\$PKG_CONFIG_PATH}
      export LD_LIBRARY_PATH='$ld_library_extra'\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}
      export CFLAGS=\"\${CFLAGS:-} -I/opt/snipeos-libdrm/usr/include -I/opt/snipeos-libdrm/usr/include/libdrm\"
      export LDFLAGS=\"\${LDFLAGS:-} -L$ld_library_extra\"
      echo \"Using staged libdrm_intel: \$(pkg-config --modversion libdrm_intel)\"
    fi
    dpkg-buildpackage -b -us -uc
  "

  # Collect BE debs only
  mkdir -p "$OUT_DIR"
  find "$CHROOT/build" -maxdepth 1 -name '*.deb' -print0 2>/dev/null | while IFS= read -r -d '' deb; do
    base=$(basename "$deb")
    case "$base" in
      *_ppc64el.deb|*_ppc64le.deb)
        echo "REJECT-LE $base"
        ;;
      *_${ARCH}.deb|*_all.deb)
        cp -v "$deb" "$OUT_DIR/"
        ;;
      *)
        echo "skip other-arch $base"
        ;;
    esac
  done
  # Also check parent of package dir (dpkg-buildpackage drops debs in parent)
  find "$CHROOT/build" -maxdepth 2 -name "*.deb" -print0 2>/dev/null | while IFS= read -r -d '' deb; do
    base=$(basename "$deb")
    case "$base" in
      *_ppc64el.deb|*_ppc64le.deb) ;;
      *_${ARCH}.deb|*_all.deb)
        cp -n -v "$deb" "$OUT_DIR/" 2>/dev/null || cp -v "$deb" "$OUT_DIR/"
        ;;
    esac
  done

  echo "--- out/$ARCH ---"
  ls -lh "$OUT_DIR" || true
}

case "$PKG" in
  wacom)
    build_one wacom "$SRC_DIR/xf86-input-wacom_0.34.99.1-1.dsc" wacom
    ;;
  libdrm)
    build_one libdrm "$SRC_DIR/libdrm_2.4.104-1.dsc" libdrm-intel
    ;;
  video-intel)
    build_one video-intel "$SRC_DIR/xserver-xorg-video-intel_2.99.917+git20200714-1.dsc" video-intel
    ;;
  video-vmware)
    build_one video-vmware "$SRC_DIR/xserver-xorg-video-vmware_13.3.0-3.dsc" video-vmware
    ;;
  all)
    build_one wacom "$SRC_DIR/xf86-input-wacom_0.34.99.1-1.dsc" wacom
    build_one libdrm "$SRC_DIR/libdrm_2.4.104-1.dsc" libdrm-intel
    build_one video-intel "$SRC_DIR/xserver-xorg-video-intel_2.99.917+git20200714-1.dsc" video-intel
    build_one video-vmware "$SRC_DIR/xserver-xorg-video-vmware_13.3.0-3.dsc" video-vmware
    ;;
  setup-only)
    echo "chroot setup only — done"
    ;;
  *)
    echo "unknown PKG=$PKG (wacom|libdrm|video-intel|video-vmware|all|setup-only)" >&2
    exit 2
    ;;
esac

echo "=== finished arch=$ARCH pkg=$PKG ==="
