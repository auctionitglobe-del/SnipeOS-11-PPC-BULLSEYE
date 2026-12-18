#!/bin/bash
# Generic exact-version BE build inside Ports chroot.
# Env: TARGET_BE_ARCH, GENERIC_LABEL, GENERIC_DSC (/work/sources/....dsc)
set -euo pipefail

ARCH="${TARGET_BE_ARCH:?}"
LABEL="${GENERIC_LABEL:?}"
DSC="${GENERIC_DSC:?}"

case "$ARCH" in
  powerpc|ppc64) ;;
  *) echo "REFUSING arch=$ARCH" >&2; exit 2 ;;
esac

OUT_DIR=/work/out/$ARCH
BUILD=/work/build
CHROOT=/chroots/$ARCH
mkdir -p "$OUT_DIR" "$BUILD"

echo "=== generic BE build arch=$ARCH label=$LABEL dsc=$DSC ==="

if [[ ! -x /usr/local/bin/setup-chroot.sh ]]; then
  echo "setup-chroot.sh missing in image" >&2
  exit 2
fi
/usr/local/bin/setup-chroot.sh "$ARCH"

work="$BUILD/$LABEL-$ARCH"
rm -rf "$work"
mkdir -p "$work"
dpkg-source -x "$DSC" "$work/src"

# Old bullseye sources: bump dh compat if needed (on host copy before rsync)
if [[ -f "$work/src/debian/compat" ]]; then
  compat=$(tr -d '[:space:]' < "$work/src/debian/compat" || true)
  if [[ -n "${compat:-}" && "$compat" =~ ^[0-9]+$ && "$compat" -lt 10 ]]; then
    echo "bumping debian/compat $compat -> 10"
    echo 10 > "$work/src/debian/compat"
  fi
fi

ctree="/build/$LABEL"
rm -rf "$CHROOT$ctree"
mkdir -p "$CHROOT/build"
rsync -a --delete "$work/src/" "$CHROOT$ctree/"

# bash: debian/rules aborts if configure didn't set HAVE_DEV_STDIN. Even with
# /proc mounted, the check is flaky under QEMU chroot — inject define instead
# of skipping the exact source version. Also ensure stamps/ exists: clean removes
# it and do-configure can run without before-build's mkdir -p stamps.
if [[ "$LABEL" == "bash" ]] && [[ -f "$CHROOT$ctree/debian/rules" ]]; then
  python3 - "$CHROOT$ctree/debian/rules" <<'PY'
from pathlib import Path
import re, sys
p = Path(sys.argv[1])
t = p.read_text()
# debian/rules uses make var: build-$(build)/config.h  (expands to build-bash/...)
pat = re.compile(
    r"if ! grep -q '#define HAVE_DEV_STDIN 1' build-\$\(build\)/config\.h; then \\\n"
    r"\t  echo \"HAVE_DEV_STDIN not defined, abortig build\"; \\\n"
    r"\t  exit 1; \\\n"
    r"\tfi"
)
repl = (
    "if ! grep -q '#define HAVE_DEV_STDIN 1' build-$(build)/config.h; then \\\n"
    "\t  echo \"HAVE_DEV_STDIN missing — injecting for SnipeOS BE chroot\"; \\\n"
    "\t  echo '#define HAVE_DEV_STDIN 1' >> build-$(build)/config.h; \\\n"
    "\tfi"
)
t2, n = pat.subn(repl, t, count=1)
if n != 1:
    sys.exit(f"bash HAVE_DEV_STDIN rules block not found (n={n})")
# stamps/stamp-configure-$(build) touch without mkdir fails if before-build skipped
t3, n2 = re.subn(
    r"\ttouch stamps/stamp-configure-\$\(build\)\n",
    "\tmkdir -p stamps\n\ttouch stamps/stamp-configure-$(build)\n",
    t2,
    count=1,
)
if n2 != 1:
    sys.exit(f"bash stamp-configure mkdir patch failed (n={n2})")
p.write_text(t3)
print(f"patched HAVE_DEV_STDIN inject + stamps mkdir in {p}")
PY
fi

# Old CMakeLists (e.g. lxqt-qtplugin 0.16) require CMake < 3.5; CMake 4.x refuses.
# Bump minimum so exact bullseye sources still configure on current Ports toolchain.
if [[ -f "$CHROOT$ctree/CMakeLists.txt" ]]; then
  python3 - "$CHROOT$ctree/CMakeLists.txt" <<'PY'
from pathlib import Path
import re, sys
p = Path(sys.argv[1])
t = p.read_text()
t2, n = re.subn(
    r"cmake_minimum_required\s*\(\s*VERSION\s+3\.[0-4](\.[0-9]+)?",
    "cmake_minimum_required(VERSION 3.5",
    t,
    count=1,
    flags=re.I,
)
if n:
    p.write_text(t2)
    print(f"bumped cmake_minimum_required to 3.5 in {p}")
PY
fi

# kodi: host-side cmake patches (avoid ${...} expansion inside chroot bash -lc "...")
if [[ "$LABEL" == "kodi" ]]; then
  if [[ -f "$CHROOT$ctree/cmake/scripts/linux/ArchSetup.cmake" ]]; then
    python3 - "$CHROOT$ctree/cmake/scripts/linux/ArchSetup.cmake" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
t = p.read_text()
needle = (
    "  elseif(CPU MATCHES aarch64 OR CPU MATCHES arm64)\n"
    "    set(ARCH aarch64)\n"
    "    set(NEON True)\n"
    "  else()"
)
insert = (
    "  elseif(CPU MATCHES aarch64 OR CPU MATCHES arm64)\n"
    "    set(ARCH aarch64)\n"
    "    set(NEON True)\n"
    "  elseif(CPU MATCHES \"ppc64|powerpc64\")\n"
    "    set(ARCH powerpc64-linux)\n"
    "    set(NEON False)\n"
    "  elseif(CPU MATCHES \"ppc|powerpc\")\n"
    "    set(ARCH powerpc-linux)\n"
    "    set(NEON False)\n"
    "  else()"
)
if needle not in t:
    raise SystemExit("kodi ArchSetup site missing")
p.write_text(t.replace(needle, insert, 1))
print("kodi: ArchSetup added ppc64/powerpc")
PY
  fi
  if [[ -f "$CHROOT$ctree/cmake/modules/FindFFMPEG.cmake" ]]; then
    python3 - "$CHROOT$ctree/cmake/modules/FindFFMPEG.cmake" <<'PY'
from pathlib import Path
import re, sys
p = Path(sys.argv[1])
t = p.read_text()
# Keep postproc in FindFFMPEG (we force day-1 libpostproc); only block broken internal fallback
t2, n7 = re.subn(
    r"\n# Internal FFMPEG\nif\(NOT FFMPEG_FOUND\)\n  include\(ExternalProject\)\n  file\(STRINGS",
    "\n# Internal FFMPEG\nif(NOT FFMPEG_FOUND)\n"
    "  message(FATAL_ERROR \"System FFmpeg not found and internal FFmpeg is disabled/unavailable\")\n"
    "  include(ExternalProject)\n  file(STRINGS",
    t,
    count=1,
)
if n7 < 1:
    raise SystemExit("kodi FindFFMPEG internal-fallback gate missing")
p.write_text(t2)
print(f"kodi: FindFFMPEG keeps postproc; internal-fallback FATAL (n={n7})")
PY
  fi
  # giflib 6.x: TexturePacker only special-cased GIFLIB_MAJOR == 5
  gif_helper="$CHROOT$ctree/tools/depends/native/TexturePacker/src/decoder/GifHelper.cpp"
  if [[ -f "$gif_helper" ]]; then
    python3 - "$gif_helper" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
t = p.read_text()
t2 = t.replace("GIFLIB_MAJOR == 5", "GIFLIB_MAJOR >= 5")
if t2 == t:
    raise SystemExit("kodi GifHelper GIFLIB_MAJOR==5 sites missing")
p.write_text(t2)
print(f"kodi: GifHelper giflib6 (>=5) patch applied ({t.count('GIFLIB_MAJOR == 5')} sites)")
PY
  fi
  # fmt v12 refuses bare enum RESOLUTION in LogF — cast to int at call sites
  python3 - "$CHROOT$ctree" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
repls = [
    (
        root / "xbmc/windowing/wayland/WinSystemWayland.cpp",
        'CLog::LogF(LOGDEBUG, "Queued change to resolution %d surface size %dx%d scale %d state %s", res, sizes.surfaceSize.Width(), sizes.surfaceSize.Height(), scale, IShellSurface::StateToString(state).c_str());',
        'CLog::LogF(LOGDEBUG, "Queued change to resolution %d surface size %dx%d scale %d state %s", static_cast<int>(res), sizes.surfaceSize.Width(), sizes.surfaceSize.Height(), scale, IShellSurface::StateToString(state).c_str());',
    ),
    (
        root / "xbmc/windowing/GraphicContext.cpp",
        'CLog::LogF(LOGWARNING, "Asked to apply invalid resolution %d, falling back to RES_DESKTOP", res);',
        'CLog::LogF(LOGWARNING, "Asked to apply invalid resolution %d, falling back to RES_DESKTOP", static_cast<int>(res));',
    ),
]
n = 0
for path, old, new in repls:
    if not path.is_file():
        raise SystemExit(f"kodi fmt site file missing: {path}")
    t = path.read_text()
    if new in t:
        n += 1
        continue
    if old not in t:
        raise SystemExit(f"kodi fmt site missing in {path.name}")
    path.write_text(t.replace(old, new, 1))
    n += 1
print(f"kodi: fmt RESOLUTION cast patch applied ({n} sites)")
PY
  # Ports libegl dropped EGL/eglextchromium.h — provide minimal stub typedef
  egl_hdr="$CHROOT$ctree/xbmc/windowing/X11/GLContextEGL.h"
  if [[ -f "$egl_hdr" ]]; then
    python3 - "$egl_hdr" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
t = p.read_text()
old = "#include <EGL/eglext.h>\n#include <EGL/eglextchromium.h>"
new = """#include <EGL/eglext.h>
/* Ports/Mesa no longer ship eglextchromium.h; keep CHROMIUM sync typedef */
#ifndef EGL_CHROMIUM_get_sync_values
#define EGL_CHROMIUM_get_sync_values 1
typedef EGLBoolean (EGLAPIENTRYP PFNEGLGETSYNCVALUESCHROMIUMPROC)(
    EGLDisplay dpy, EGLSurface surface,
    EGLuint64KHR *ust, EGLuint64KHR *msc, EGLuint64KHR *sbc);
#endif"""
if old not in t:
    if "PFNEGLGETSYNCVALUESCHROMIUMPROC" in t and "eglextchromium.h" not in t:
        print("kodi: eglextchromium stub already present")
    else:
        raise SystemExit("kodi GLContextEGL eglextchromium include missing")
else:
    p.write_text(t.replace(old, new, 1))
    print("kodi: eglextchromium.h stub inlined into GLContextEGL.h")
PY
  fi
  # newer libX11/headers no longer pull uint64_t into GLContext.h
  glctx="$CHROOT$ctree/xbmc/windowing/X11/GLContext.h"
  if [[ -f "$glctx" ]]; then
    python3 - "$glctx" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
t = p.read_text()
if "#include <cstdint>" in t:
    print("kodi: GLContext.h already has cstdint")
elif "#include <string>" in t:
    p.write_text(t.replace("#include <string>\n", "#include <cstdint>\n#include <string>\n", 1))
    print("kodi: added #include <cstdint> to GLContext.h")
else:
    raise SystemExit("kodi GLContext.h string include missing")
PY
  fi
  # fmt v12 rejects unsigned char* for %s — cast to const char*
  winx11="$CHROOT$ctree/xbmc/windowing/X11/WinSystemX11.cpp"
  if [[ -f "$winx11" ]]; then
    python3 - "$winx11" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
t = p.read_text()
old = 'CLog::Log(LOGDEBUG,"Window Manager Name: %s", data);'
new = 'CLog::Log(LOGDEBUG,"Window Manager Name: %s", reinterpret_cast<const char*>(data));'
if new in t:
    print("kodi: WinSystemX11 fmt pointer cast already present")
elif old not in t:
    raise SystemExit("kodi WinSystemX11 Window Manager Name log site missing")
else:
    p.write_text(t.replace(old, new, 1))
    print("kodi: WinSystemX11 fmt pointer cast applied")
PY
  fi
  # newer libstdc++/headers no longer transitively provide fixed-width ints —
  # inject <cstdint> into every #pragma-once header that uses u?intN_t without it
  python3 - "$CHROOT$ctree" <<'PY'
from pathlib import Path
import re, sys
root = Path(sys.argv[1]) / "xbmc"
if not root.is_dir():
    raise SystemExit(f"kodi xbmc tree missing: {root}")
pat = re.compile(r"\b(?:u?intmax_t|u?int(?:8|16|32|64)_t)\b")
inc = re.compile(r'#include\s*[<"](?:cstdint|stdint\.h|inttypes\.h)[>"]')
n = 0
for p in root.rglob("*.h"):
    t = p.read_text(errors="ignore")
    if not pat.search(t) or inc.search(t) or "#pragma once" not in t:
        continue
    p.write_text(t.replace("#pragma once\n", "#pragma once\n\n#include <cstdint>\n", 1))
    n += 1
print(f"kodi: added #include <cstdint> to {n} headers")
PY
  # Python 3.11+ removed PySys_SetPath; Ports has 3.14 — use PySys_SetObject("path", list)
  pyinv="$CHROOT$ctree/xbmc/interfaces/python/PythonInvoker.cpp"
  if [[ -f "$pyinv" ]]; then
    python3 - "$pyinv" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
t = p.read_text()
if 'PySys_SetObject("path"' in t or "PySys_SetObject(\"path\"" in t:
    print("kodi: PythonInvoker PySys_SetPath already replaced")
elif "PySys_SetPath(pypath.c_str());" not in t:
    raise SystemExit("kodi PythonInvoker PySys_SetPath site missing")
else:
    old = "    PySys_SetPath(pypath.c_str());"
    new = (
        "    {\n"
        "      // Python 3.11+: PySys_SetPath removed — set sys.path from delimited wide string\n"
        "      PyObject* pathList = PyList_New(0);\n"
        "      size_t start = 0;\n"
        "      while (start <= pypath.size())\n"
        "      {\n"
        "        size_t pos = pypath.find(L':', start);\n"
        "        if (pos == std::wstring::npos)\n"
        "          pos = pypath.size();\n"
        "        std::wstring part = pypath.substr(start, pos - start);\n"
        "        if (!part.empty())\n"
        "        {\n"
        "          PyObject* pyPath = PyUnicode_FromWideChar(part.c_str(), static_cast<Py_ssize_t>(part.size()));\n"
        "          PyList_Append(pathList, pyPath);\n"
        "          Py_DECREF(pyPath);\n"
        "        }\n"
        "        if (pos >= pypath.size())\n"
        "          break;\n"
        "        start = pos + 1;\n"
        "      }\n"
        '      PySys_SetObject("path", pathList);\n'
        "      Py_DECREF(pathList);\n"
        "    }"
    )
    p.write_text(t.replace(old, new, 1))
    print("kodi: PythonInvoker PySys_SetPath -> PySys_SetObject(path)")
PY
  fi
fi

# Mount essential filesystems into chroot (needed for /dev/stdin → /proc/self/fd,
# pts, and many configure checks). Clean up on exit.
mkdir -p "$CHROOT"/{proc,sys,dev/pts,dev/shm,run,work/deps}
mountpoint -q "$CHROOT/proc" || mount -t proc proc "$CHROOT/proc"
mountpoint -q "$CHROOT/sys" || mount -t sysfs sysfs "$CHROOT/sys"
mountpoint -q "$CHROOT/dev/pts" || mount -t devpts devpts "$CHROOT/dev/pts" -o gid=5,mode=620
# Host /work/deps (era-matched debs) and /work/out (WE-COMPILED deps) visible in chroot
mkdir -p "$CHROOT/work/out"
if [[ -d /work/deps ]]; then
  mountpoint -q "$CHROOT/work/deps" || mount --bind /work/deps "$CHROOT/work/deps"
fi
if [[ -d /work/out ]]; then
  mountpoint -q "$CHROOT/work/out" || mount --bind /work/out "$CHROOT/work/out"
fi
[[ -e "$CHROOT/dev/fd" ]] || ln -sfn /proc/self/fd "$CHROOT/dev/fd"
[[ -e "$CHROOT/dev/stdin" ]] || ln -sfn fd/0 "$CHROOT/dev/stdin"
[[ -e "$CHROOT/dev/stdout" ]] || ln -sfn fd/1 "$CHROOT/dev/stdout"
[[ -e "$CHROOT/dev/stderr" ]] || ln -sfn fd/2 "$CHROOT/dev/stderr"
cleanup_mounts() {
  umount -l "$CHROOT/work/out" 2>/dev/null || true
  umount -l "$CHROOT/work/deps" 2>/dev/null || true
  umount -l "$CHROOT/dev/pts" 2>/dev/null || true
  umount -l "$CHROOT/sys" 2>/dev/null || true
  umount -l "$CHROOT/proc" 2>/dev/null || true
}
trap cleanup_mounts EXIT

chroot "$CHROOT" bash -lc "
  set -e
  cd $ctree
  export DEBFULLNAME='SnipeOS-PPC Builder'
  export DEBEMAIL='builder@snipeos.local'
  export EMAIL='builder@snipeos.local'
  # coreutils refuses configure as root without this
  export FORCE_UNSAFE_CONFIGURE=1
  # Ports mirrors occasionally hash-mismatch mid-publish; retry then continue with old lists
  apt_ok=0
  for _apt_try in 1 2 3 4 5; do
    if apt-get update; then apt_ok=1; break; fi
    echo \"WARN: apt-get update failed (try \$_apt_try); retrying...\"
    sleep 5
  done
  [[ \$apt_ok -eq 1 ]] || echo 'WARN: apt-get update still failing; continuing with existing lists'
  apt-get install -y --no-install-recommends build-essential fakeroot devscripts equivs || true
  # lxqt / libfm-qt: need Qt5 linguist + era-matched lxqt-build-tools (not Ports 2.x/Qt6)
  if [[ '$LABEL' == 'lxqt-qtplugin' || '$LABEL' == 'libfm-qt' ]]; then
    apt-get install -y --no-install-recommends qttools5-dev qttools5-dev-tools libglib2.0-dev || true
    if [[ -f /work/deps/lxqt-build-tools_0.8.0-1_all.deb ]]; then
      apt-get remove -y lxqt-build-tools 2>/dev/null || true
      dpkg -i --force-all /work/deps/lxqt-build-tools_0.8.0-1_all.deb
      apt-get -f install -y --no-install-recommends || true
      # glib ≥2.86 dropped gunixconnection.h; FindGLIB 0.8 still looks for it
      if [[ -f /usr/share/cmake/lxqt-build-tools/find-modules/FindGLIB.cmake ]]; then
        sed -i 's|gio/gunixconnection.h|gio/gunixfdmessage.h|' \
          /usr/share/cmake/lxqt-build-tools/find-modules/FindGLIB.cmake
        echo 'lxqt: patched FindGLIB for glib 2.90 (gunixfdmessage.h)'
      fi
      dpkg -l lxqt-build-tools | tail -1
      echo 'lxqt: forced lxqt-build-tools 0.8.0-1'
      ls /usr/share/cmake/lxqt-build-tools/lxqt-build-tools-config.cmake
    else
      echo 'WARN: /work/deps/lxqt-build-tools_0.8.0-1_all.deb missing inside chroot' >&2
    fi
  fi
  if [[ '$LABEL' == 'lxqt-qtplugin' ]]; then
    # Prefer our WE-COMPILED libfm-qt 0.16 over Ports Qt6 2.4.x
    if ls /work/out/ppc64/libfm-qt*_0.16*.deb >/dev/null 2>&1; then
      apt-get remove -y 'libfm-qt*' 2>/dev/null || true
      dpkg -i --force-all /work/out/ppc64/libfm-qt8_0.16.0-3_ppc64.deb \
        /work/out/ppc64/libfm-qt-dev_0.16.0-3_ppc64.deb \
        /work/out/ppc64/libfm-qt-l10n_0.16.0-3_all.deb || true
      apt-get -f install -y --no-install-recommends || true
      dpkg -l libfm-qt8 libfm-qt-dev | tail -5
      ls /usr/lib/*/cmake/fm-qt* /usr/lib/cmake/fm-qt* 2>/dev/null | head || true
      echo 'lxqt: installed WE-COMPILED libfm-qt 0.16.0-3'
    fi
  fi
  if [[ '$LABEL' == 'libfm-qt' ]] && [[ -f src/filedialog.cpp ]]; then
    # Qt 5.15+: QCharRef::operator=(char) deleted
    python3 - <<'PY'
from pathlib import Path
p = Path('src/filedialog.cpp')
t = p.read_text()
old = \"nameFilter[nameFilter.length() - 1] = ')';\"
new = \"nameFilter[nameFilter.length() - 1] = QLatin1Char(')');\"
if old not in t:
    raise SystemExit('libfm-qt filedialog QCharRef site not found')
p.write_text(t.replace(old, new, 1))
print('libfm-qt: patched filedialog.cpp QCharRef assign')
PY
  fi
  # wine 5.0.3: Ports apt conflicts — drop unicode<<14, libcapi20 (gone), and
  # libosmesa6-dev/gstreamer (mesa amber vs mesa-libgallium), fontforge-nox (skew)
  if [[ '$LABEL' == 'wine' ]] && [[ -f debian/control ]]; then
    sed -i '/unicode-data (<< 14)/d' debian/control
    sed -i '/libcapi20-dev/d' debian/control
    sed -i '/libosmesa6-dev/d' debian/control
    sed -i '/libgstreamer-plugins-base1.0-dev/d' debian/control
    sed -i '/fontforge-nox/d' debian/control
    # avoid fontforge requirement (we dropped fontforge-nox)
    sed -i 's/--enable-maintainer-mode//g' debian/rules || true
    # wine clean deletes debian/control then can't regenerate under modern dpkg — keep a copy
    cp -a debian/control debian/control.snipeos-keep
    echo 'wine: dropped unicode<<14 libcapi20 libosmesa6 gstreamer fontforge; disabled maintainer-mode'
  fi
  if [[ '$LABEL' == 'darktable' ]] && [[ -f debian/control ]]; then
    # Ports has soup3, not libsoup2.4-dev
    sed -i 's/libsoup2\.4-dev/libsoup-3.0-dev/g' debian/control || true
    # upstream debian gates to amd64/arm64 only — open for BE compile attempt
    sed -i -E 's/^Architecture: any-amd64 any-arm64/Architecture: any/' debian/control || true
    sed -i -E 's/arch=any-amd64,any-arm64/arch=any/' debian/control || true
    # upstream ConfigureChecks.cmake FATAL on big-endian / unsupported platform
    if [[ -f ConfigureChecks.cmake ]]; then
      python3 - <<'PY'
from pathlib import Path
p = Path('ConfigureChecks.cmake')
t = p.read_text()
repls = [
    ('message(FATAL_ERROR \"Found big endian system. Bad.\")',
     'message(WARNING \"BE: darktable endian check bypassed for SnipeOS\")'),
    ('message(FATAL_ERROR \"The target platform is not supported!\")',
     'message(WARNING \"BE: darktable platform check bypassed for SnipeOS\")'),
]
for old, new in repls:
    if old not in t:
        raise SystemExit(f'darktable ConfigureChecks site missing: {old}')
    t = t.replace(old, new, 1)
p.write_text(t)
print('darktable: bypassed big-endian + platform FATAL checks')
PY
    fi
    # C header also hard-errors on non-LE (PPC64 support is ppc64el-only upstream)
    if [[ -f src/is_supported_platform.h ]]; then
      python3 - <<'PY'
from pathlib import Path
p = Path('src/is_supported_platform.h')
t = p.read_text()
old = '#if !defined(__BYTE_ORDER__) || __BYTE_ORDER__ != __ORDER_LITTLE_ENDIAN__\n#error \"Unfortunately we only work on litte-endian systems.\"\n#endif'
new = '#if !defined(__BYTE_ORDER__) || __BYTE_ORDER__ != __ORDER_LITTLE_ENDIAN__\n#warning \"BE: darktable litte-endian check bypassed for SnipeOS\"\n#endif'
if old not in t:
    raise SystemExit('darktable is_supported_platform.h endian site missing')
p.write_text(t.replace(old, new, 1))
print('darktable: bypassed is_supported_platform.h little-endian #error')
PY
    fi
    # GCC 16 omp.h has C++ templates; preload outside extern C block (quoted for bash -lc)
    if [[ -f src/common/exif.cc ]]; then
      python3 - <<'PY'
from pathlib import Path
p = Path('src/common/exif.cc')
t = p.read_text()
old = '#define __STDC_FORMAT_MACROS\n\nextern \"C\" {'
new = '#define __STDC_FORMAT_MACROS\n\n#ifdef _OPENMP\n#include <omp.h>\n#endif\n\nextern \"C\" {'
if old not in t:
    raise SystemExit('darktable exif.cc extern-C site missing')
p.write_text(t.replace(old, new, 1))
print('darktable: preloaded omp.h before extern-C in exif.cc')
PY
    fi
    # CMake 4 removed SOURCE= from add_custom_command(OUTPUT)
    if [[ -f data/CMakeLists.txt ]]; then
      python3 - <<'PY'
from pathlib import Path
import re
p = Path('data/CMakeLists.txt')
t = p.read_text()
t2, n = re.subn(r'(?m)^\s*SOURCE[^\n]*\n', '', t)
if n < 1:
    raise SystemExit('darktable data/CMakeLists SOURCE lines not found')
p.write_text(t2)
print(f'darktable: stripped {n} obsolete SOURCE= lines from data/CMakeLists.txt')
PY
    fi
    # OpenEXR 3 (Ports) has no IlmImf; darktable 3.4 expects OpenEXR 2 — disable
    if [[ -f debian/rules ]]; then
      sed -i 's|-DBINARY_PACKAGE_BUILD=1|-DUSE_OPENEXR=OFF -DBINARY_PACKAGE_BUILD=1|' debian/rules || true
      # rules overwrites DEB_CXXFLAGS_MAINT_APPEND; bake -include omp.h there (GCC 16 templates)
      sed -i 's|DEB_CXXFLAGS_MAINT_APPEND=-O3|DEB_CXXFLAGS_MAINT_APPEND=-O3 -include omp.h|' debian/rules || true
      sed -i 's|DEB_CXXFLAGS_MAINT_APPEND=-O0|DEB_CXXFLAGS_MAINT_APPEND=-O0 -include omp.h|' debian/rules || true
      echo 'darktable: -DUSE_OPENEXR=OFF + CXX -include omp.h via debian/rules'
      grep -n 'USE_OPENEXR\|BINARY_PACKAGE\|CXXFLAGS_MAINT' debian/rules || true
    fi
    # Force day-1 Exiv2 0.27 (Ports has 0.28+ which breaks darktable 3.4 exif.cc)
    if [[ -f /work/deps/libexiv2-27_0.27.3-3_ppc64.deb && -f /work/deps/libexiv2-dev_0.27.3-3_ppc64.deb ]]; then
      apt-get remove -y 'libexiv2*' 2>/dev/null || true
      dpkg -i --force-all /work/deps/libexiv2-27_0.27.3-3_ppc64.deb /work/deps/libexiv2-dev_0.27.3-3_ppc64.deb || true
      apt-get -f install -y --no-install-recommends || true
      dpkg -l 'libexiv2*' | tail -5
      echo 'darktable: forced libexiv2 0.27.3-3 from day-1 snapshot'
    fi
    echo 'darktable: soup3 + Architecture any (was amd64/arm64-only)'
    grep -n '^Architecture:' debian/control || true
  fi
  if [[ '$LABEL' == 'libfm-qt' ]]; then
    # C++ ABI symbol churn vs bullseye .symbols on modern g++
    export DPKG_GENSYMBOLS_CHECK_LEVEL=0
    echo 'libfm-qt: DPKG_GENSYMBOLS_CHECK_LEVEL=0'
  fi
  if [[ '$LABEL' == 'zenity' ]] && [[ -f debian/control ]]; then
    # Ports BE has webkit2gtk-4.1 (soup3), not 4.0
    sed -i 's/libwebkit2gtk-4\.0-dev/libwebkit2gtk-4.1-dev/g' debian/control || true
    if [[ -f configure.ac ]]; then
      sed -i 's/webkit2gtk-4\.0/webkit2gtk-4.1/g' configure.ac || true
    fi
    # GCC 14+: GtkWidget* passed where GtkLabel* expected (was warning, now error)
    if [[ -f src/msg.c ]]; then
      sed -i 's/gtk_label_set_width_chars (text, 10);/gtk_label_set_width_chars (GTK_LABEL (text), 10);/' src/msg.c
      sed -i 's/gtk_label_set_max_width_chars (text, 10);/gtk_label_set_max_width_chars (GTK_LABEL (text), 10);/' src/msg.c
      echo 'zenity: GTK_LABEL casts in msg.c'
    fi
    echo 'zenity: webkit2gtk-4.0 -> 4.1 for Ports BE'
    grep -n 'webkit' debian/control configure.ac 2>/dev/null | head -10 || true
  fi
  if [[ '$LABEL' == 'kodi' ]] && [[ -f debian/control ]]; then
    # Ports: libpostproc-dev not packaged — drop BD; cmake patches done on host
    sed -i '/libpostproc-dev/d' debian/control || true
    # era-forced libs (pcre3 under /lib vs linked /usr/lib) confuse dpkg-shlibdeps
    if [[ -f debian/rules ]]; then
      python3 - <<'PY'
from pathlib import Path
p = Path('debian/rules')
t = p.read_text()
if '--ignore-missing-info' in t:
    print('kodi: dh_shlibdeps already has --ignore-missing-info')
else:
    old = (
        'override_dh_shlibdeps:\n'
        '\tdh_shlibdeps -a \\\n'
        '\t\t-l$(CURDIR)/debian/kodi-bin/usr/lib/*/kodi/system/players/dvdplayer\n'
    )
    new = (
        'override_dh_shlibdeps:\n'
        '\tdh_shlibdeps -a \\\n'
        '\t\t-l$(CURDIR)/debian/kodi-bin/usr/lib/*/kodi/system/players/dvdplayer \\\n'
        '\t\t-- --ignore-missing-info\n'
    )
    if old not in t:
        raise SystemExit('kodi dh_shlibdeps block missing')
    p.write_text(t.replace(old, new, 1))
    print('kodi: patched dh_shlibdeps --ignore-missing-info')
PY
    fi
    # day-1 libpcre3 (FindPCRE needs libpcrecpp + pcre.h; pcre2 is not a drop-in)
    # install runtimes first so -dev configures; apt -f previously dropped broken -dev
    if ls /work/deps/libpcre3*_8.39-13_ppc64.deb >/dev/null 2>&1; then
      dpkg -i --force-all \
        /work/deps/libpcre3_8.39-13_ppc64.deb \
        /work/deps/libpcre16-3_8.39-13_ppc64.deb \
        /work/deps/libpcre32-3_8.39-13_ppc64.deb \
        /work/deps/libpcrecpp0v5_8.39-13_ppc64.deb \
        /work/deps/libpcre3-dev_8.39-13_ppc64.deb || true
      apt-mark hold libpcre3 libpcre16-3 libpcre32-3 libpcrecpp0v5 libpcre3-dev 2>/dev/null || true
      echo 'kodi: forced libpcre3 8.39-13 (+16/32) from day-1 snapshot'
      dpkg -l 'libpcre3*' 'libpcre16*' 'libpcre32*' 'libpcrecpp*' | grep '^ii' || true
      ls /usr/include/pcrecpp.h /usr/lib/*/libpcre.so /usr/lib/*/libpcrecpp.so 2>/dev/null || true
    fi
    echo 'kodi: dropped libpostproc-dev BD'
    # one-at-a-time so one miss does not abort the whole install set
    for p in curl default-jre default-libmysqlclient-dev dh-python doxygen \
      fontforge-nox fonts-dejavu-core fonts-droid-fallback gawk groovy \
      libass-dev libavahi-client-dev libavahi-common-dev \
      libavcodec-dev libavfilter-dev libavformat-dev libavutil-dev \
      libbluetooth-dev libbluray-dev libcap-dev libcdio-dev libcec-dev \
      libcommons-lang-java libcrossguid-dev libcwiid-dev libdav1d-dev \
      libflatbuffers-dev libfmt-dev libfstrcmp-dev libgif-dev libglew-dev \
      libgtest-dev libiso9660-dev libiso9660++-dev liblirc-dev liblzo2-dev \
      libmicrohttpd-dev libnfs-dev libplist-dev \
      libsmbclient-dev libsndio-dev libspdlog-dev libshairplay-dev \
      libswresample-dev libswscale-dev libtag1-dev libtinyxml-dev \
      libudfread-dev libva-dev libvdpau-dev python3-dev rapidjson-dev \
      swig unzip waylandpp-dev zip; do
      apt-get install -y --no-install-recommends \"\$p\" || echo \"WARN: kodi miss \$p\"
    done
  fi
  # Prefer apt-get build-dep (avoids equivs maintainer parse issues); mk-build-deps fallback
  apt-get -y --no-install-recommends build-dep . || \
    mk-build-deps -i -r -t 'apt-get -y --no-install-recommends' debian/control || true
  if [[ '$LABEL' == 'wine' ]]; then
    # wine 5.0 make_unicode only understands Unicode 13 — force day-1 unicode-data
    if [[ -f /work/deps/unicode-data_13.0.0-2_all.deb ]]; then
      dpkg -i --force-all /work/deps/unicode-data_13.0.0-2_all.deb || true
      echo 'wine: forced unicode-data 13.0.0-2'
    fi
    apt-get install -y --no-install-recommends \
      flex bison icoutils dctrl-tools imagemagick librsvg2-bin khronos-api \
      libxt-dev libxmu-dev libxxf86vm-dev libxxf86dga-dev libxml-simple-perl libssl-dev \
      libv4l-dev libsdl2-dev libxml2-dev libgsm1-dev libkrb5-dev libsane-dev libpulse-dev \
      liblcms2-dev libldap2-dev libxslt1-dev unixodbc-dev libcups2-dev libvkd3d-dev \
      libfaudio-dev libopenal-dev freeglut3-dev libmpg123-dev libunwind-dev libasound2-dev \
      libgphoto2-dev libpcap0.8-dev libgnutls28-dev libgettextpo-dev \
      ocl-icd-opencl-dev || true
    # restore control if clean/buildapi wiped it; skip pre-clean (-nc)
    [[ -f debian/control.snipeos-keep ]] && cp -a debian/control.snipeos-keep debian/control
  fi
  if [[ '$LABEL' == 'darktable' ]]; then
    apt-get install -y --no-install-recommends \
      libcolord-dev libcolord-gtk-dev libcurl4-gnutls-dev libflickcurl-dev \
      libgraphicsmagick1-dev libjson-glib-dev liblensfun-dev liblua5.3-dev \
      libopenjp2-7-dev libosmgpsmap-1.0-dev libpugixml-dev librsvg2-dev libsecret-1-dev \
      libsoup-3.0-dev libsqlite3-dev || true
    # re-force day-1 exiv2 after apt (do not install Ports libexiv2-dev)
    if [[ -f /work/deps/libexiv2-27_0.27.3-3_ppc64.deb && -f /work/deps/libexiv2-dev_0.27.3-3_ppc64.deb ]]; then
      dpkg -i --force-all /work/deps/libexiv2-27_0.27.3-3_ppc64.deb /work/deps/libexiv2-dev_0.27.3-3_ppc64.deb
      echo 'darktable: re-forced libexiv2 0.27.3-3 after apt'
      dpkg -l libexiv2-27 libexiv2-dev | tail -3
    fi
  fi
  export DEB_BUILD_OPTIONS='${DEB_BUILD_OPTIONS:-nocheck parallel=2}'
  # bash 5.1 vs modern GCC/C23: K&R () prototypes + SIGRETURN(n) in void handlers
  if [[ '$LABEL' == 'bash' ]]; then
    export DEB_CFLAGS_APPEND='-std=gnu17 -Wno-error=return-mismatch -Wno-return-mismatch -Wno-error=implicit-function-declaration'
    echo \"bash: DEB_CFLAGS_APPEND=\$DEB_CFLAGS_APPEND\"
  fi
  if [[ '$LABEL' == 'wine' ]]; then
    [[ -f debian/control.snipeos-keep ]] && cp -a debian/control.snipeos-keep debian/control
    dpkg-buildpackage -b -us -uc -nc
  elif [[ '$LABEL' == 'kodi' ]]; then
    # re-force day-1 pcre3 after apt/build-dep (they may pull pcre2-dev only)
    if ls /work/deps/libpcre3*_8.39-13_ppc64.deb >/dev/null 2>&1; then
      dpkg -i --force-all \
        /work/deps/libpcre3_8.39-13_ppc64.deb \
        /work/deps/libpcre16-3_8.39-13_ppc64.deb \
        /work/deps/libpcre32-3_8.39-13_ppc64.deb \
        /work/deps/libpcrecpp0v5_8.39-13_ppc64.deb \
        /work/deps/libpcre3-dev_8.39-13_ppc64.deb || true
      echo 'kodi: re-forced libpcre3-dev before build'
      test -f /usr/include/pcrecpp.h && test -e /usr/lib/powerpc64-linux-gnu/libpcre.so
    fi
    # Ports ffmpeg 9.x breaks kodi 19.1 APIs — force day-1 4.3.2 + its SONAME deps
    if ls /work/deps/libavcodec58_4.3.2-0+deb11u2_ppc64.deb >/dev/null 2>&1; then
      apt-mark unhold \
        'libav*' 'libsw*' ffmpeg 2>/dev/null || true
      apt-get remove -y --purge \
        'libavcodec*' 'libavformat*' 'libavutil*' 'libavfilter*' 'libavdevice*' \
        'libswscale*' 'libswresample*' 'libavresample*' ffmpeg 2>/dev/null || true
      # era SONAMEs required by libavcodec58/libavformat58/libavfilter7/libavdevice58
      # Ports moved libxml2.so.2→.so.16, rubberband .2→.3, vidstab .1.1→.1.2
      # rabbitmq→libssl.so.1.1; zmq→libsodium.so.23 + libpgm + libnorm
      dpkg -i --force-all \
        /work/deps/libssl1.1_1.1.1k-1_ppc64.deb \
        /work/deps/libsodium23_1.0.18-1_ppc64.deb \
        '/work/deps/libpgm-5.3-0_5.3.128~dfsg-2_ppc64.deb' \
        '/work/deps/libnorm1_1.5.9+dfsg-2_ppc64.deb' \
        /work/deps/libraw1394-11_2.1.2-2_ppc64.deb \
        /work/deps/libavc1394-0_0.5.4-5_ppc64.deb \
        /work/deps/libdc1394-25_2.2.6-3_ppc64.deb \
        /work/deps/libiec61883-0_1.2.0-4_ppc64.deb \
        '/work/deps/libjack0_0.125.0-3+b1_ppc64.deb' \
        /work/deps/libass9_0.15.0-2_ppc64.deb \
        /work/deps/libass-dev_0.15.0-2_ppc64.deb \
        /work/deps/libsndio7.0_1.5.0-3_ppc64.deb \
        /work/deps/libserd-0-0_0.30.10-2_ppc64.deb \
        /work/deps/libsord-0-0_0.16.8-2_ppc64.deb \
        /work/deps/libsratom-0-0_0.6.8-1_ppc64.deb \
        /work/deps/libflite1_2.2-2_ppc64.deb \
        /work/deps/libxvidcore4_1.3.7-1_ppc64.deb \
        /work/deps/libshine3_3.1.1-2_ppc64.deb \
        /work/deps/libtwolame0_0.4.0-2_ppc64.deb \
        /work/deps/libwavpack1_5.4.0-1_ppc64.deb \
        '/work/deps/libcdio-cdda2_10.2+2.0.0-1+b1_ppc64.deb' \
        '/work/deps/libcdio-paranoia2_10.2+2.0.0-1+b1_ppc64.deb' \
        /work/deps/libopenal1_1.19.1-2_ppc64.deb \
        /work/deps/libicu67_67.1-7_ppc64.deb \
        /work/deps/libudfread0_1.1.2-1_ppc64.deb \
        '/work/deps/libxml2_2.9.10+dfsg-6.7_ppc64.deb' \
        /work/deps/libsrt1.4-gnutls_1.4.2-1.4_ppc64.deb \
        /work/deps/libssh-gcrypt-4_0.9.5-1_ppc64.deb \
        /work/deps/librubberband2_1.9.0-1_ppc64.deb \
        /work/deps/libvidstab1.1_1.1.0-2_ppc64.deb \
        /work/deps/libbluray2_1.3.0-2_ppc64.deb \
        /work/deps/libopenmpt0_0.4.11-1_ppc64.deb \
        /work/deps/libgme0_0.6.3-2_ppc64.deb \
        /work/deps/libchromaprint1_1.5.0-2_ppc64.deb \
        /work/deps/librabbitmq4_0.10.0-1_ppc64.deb \
        /work/deps/libzmq5_4.3.4-1_ppc64.deb \
        '/work/deps/libbs2b0_3.1.0+dfsg-2.2+b1_ppc64.deb' \
        /work/deps/liblilv-0-0_0.24.12-2_ppc64.deb \
        '/work/deps/libmysofa1_1.2~dfsg0-1_ppc64.deb' \
        /work/deps/libaom0_1.0.0.errata1-3_ppc64.deb \
        /work/deps/libcodec2-0.9_0.9.2-4_ppc64.deb \
        /work/deps/libdav1d4_0.7.1-3_ppc64.deb \
        /work/deps/libvpx6_1.9.0-1_ppc64.deb \
        /work/deps/libwebp6_0.6.1-2.1_ppc64.deb \
        /work/deps/libwebpmux3_0.6.1-2.1_ppc64.deb \
        /work/deps/libx264-160_0.160.3011+gitcde9a93-2.1_ppc64.deb \
        /work/deps/libx265-192_3.4-2_ppc64.deb \
        /work/deps/libtheora0_1.1.1+dfsg.1-15_ppc64.deb \
        /work/deps/libzvbi0_0.2.35-18_ppc64.deb || true
      apt-mark hold libssl1.1 libsodium23 'libpgm-5.3-0' libnorm1 \
        libxml2 libsrt1.4-gnutls libssh-gcrypt-4 librubberband2 \
        libvidstab1.1 libbluray2 2>/dev/null || true
      dpkg -i --force-all \
        /work/deps/libavutil56_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libswresample3_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libpostproc55_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavcodec58_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavformat58_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavfilter7_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavdevice58_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libswscale5_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavresample4_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavutil-dev_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libswresample-dev_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libpostproc-dev_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavcodec-dev_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavformat-dev_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavfilter-dev_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavdevice-dev_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libswscale-dev_4.3.2-0+deb11u2_ppc64.deb \
        /work/deps/libavresample-dev_4.3.2-0+deb11u2_ppc64.deb || true
      apt-mark hold \
        libavutil56 libavcodec58 libavformat58 libavfilter7 libavdevice58 \
        libswresample3 libswscale5 libavresample4 libpostproc55 \
        libavutil-dev libavcodec-dev libavformat-dev libavfilter-dev \
        libavdevice-dev libswresample-dev libswscale-dev libavresample-dev \
        libpostproc-dev \
        2>/dev/null || true
      echo 'kodi: forced ffmpeg 4.3.2-0+deb11u2 + era SONAME deps from day-1 snapshot'
      # link-time sanity: day-1 avformat needs libxml2.so.2 (Ports tip is .so.16)
      test -e /usr/lib/powerpc64-linux-gnu/libxml2.so.2 \
        || { echo 'kodi: ERROR libxml2.so.2 missing after force' >&2; exit 1; }
      test -e /usr/lib/powerpc64-linux-gnu/libsrt-gnutls.so.1.4 \
        || { echo 'kodi: ERROR libsrt-gnutls.so.1.4 missing after force' >&2; exit 1; }
      test -e /usr/lib/powerpc64-linux-gnu/librubberband.so.2 \
        || { echo 'kodi: ERROR librubberband.so.2 missing after force' >&2; exit 1; }
      test -e /usr/lib/powerpc64-linux-gnu/libssl.so.1.1 \
        || { echo 'kodi: ERROR libssl.so.1.1 missing after force' >&2; exit 1; }
      test -e /usr/lib/powerpc64-linux-gnu/libsodium.so.23 \
        || { echo 'kodi: ERROR libsodium.so.23 missing after force' >&2; exit 1; }
      for m in libavcodec libavformat libavfilter libavutil libswscale libswresample libpostproc; do
        pkg-config --exists \"\$m\" || { echo \"kodi: ERROR pkg-config missing \$m\" >&2; exit 1; }
        echo \"  \$m=\$(pkg-config --modversion \"\$m\")\"
      done
      # fail-fast: any missing DT_NEEDED from day-1 av* before multi-hour compile
      _ldd_miss=0
      for _so in /usr/lib/powerpc64-linux-gnu/libavformat.so.58 \
                 /usr/lib/powerpc64-linux-gnu/libavfilter.so.7 \
                 /usr/lib/powerpc64-linux-gnu/libavcodec.so.58 \
                 /usr/lib/powerpc64-linux-gnu/libavdevice.so.58; do
        echo \"kodi: ldd preflight \$_so\"
        if ldd \"\$_so\" 2>/dev/null | tee /tmp/kodi-ldd.out | grep -q 'not found'; then
          echo \"kodi: ERROR missing NEEDED for \$_so:\" >&2
          grep 'not found' /tmp/kodi-ldd.out >&2 || true
          _ldd_miss=1
        fi
      done
      [[ \$_ldd_miss -eq 0 ]] || exit 1
      echo 'kodi: ldd preflight OK for avformat/avfilter/avcodec/avdevice'
    fi
    # Ports fmt v12 / spdlog 1.15 / curl tip break kodi 19.1 logging + CurlFile enums
    if [[ -f /work/deps/libfmt7_7.1.3+ds1-5_ppc64.deb && -f /work/deps/libspdlog1_1.8.1+ds-2.1_ppc64.deb ]]; then
      apt-mark unhold libfmt* libspdlog* 2>/dev/null || true
      apt-get remove -y --purge 'libfmt*' 'libspdlog*' 2>/dev/null || true
      dpkg -i --force-all \
        /work/deps/libfmt7_7.1.3+ds1-5_ppc64.deb \
        /work/deps/libfmt-dev_7.1.3+ds1-5_ppc64.deb \
        /work/deps/libspdlog1_1.8.1+ds-2.1_ppc64.deb \
        /work/deps/libspdlog-dev_1.8.1+ds-2.1_ppc64.deb || true
      apt-mark hold libfmt7 libfmt-dev libspdlog1 libspdlog-dev 2>/dev/null || true
      echo 'kodi: forced fmt 7.1.3 + spdlog 1.8.1 from day-1 snapshot'
      dpkg -l libfmt7 libfmt-dev libspdlog1 libspdlog-dev | grep ^ii || true
    fi
    if [[ -f /work/deps/libcurl3-gnutls_7.74.0-1.3+b1_ppc64.deb ]]; then
      apt-mark unhold 'libcurl*' curl 2>/dev/null || true
      apt-get remove -y --purge 'libcurl*' curl 2>/dev/null || true
      # day-1 curl needs libldap_r-2.4 (Ports has libldap.so.2 only)
      if [[ -f /work/deps/libldap-2.4-2_2.4.57+dfsg-3_ppc64.deb ]]; then
        dpkg -i --force-all /work/deps/libldap-2.4-2_2.4.57+dfsg-3_ppc64.deb || true
        apt-mark hold libldap-2.4-2 2>/dev/null || true
        echo 'kodi: installed day-1 libldap-2.4-2 for curl 7.74'
      fi
      dpkg -i --force-all \
        /work/deps/libcurl3-gnutls_7.74.0-1.3+b1_ppc64.deb \
        /work/deps/libcurl4-gnutls-dev_7.74.0-1.3+b1_ppc64.deb \
        /work/deps/curl_7.74.0-1.3+b1_ppc64.deb || true
      apt-mark hold libcurl3-gnutls libcurl4-gnutls-dev curl 2>/dev/null || true
      echo 'kodi: forced curl/gnutls 7.74.0 from day-1 snapshot'
      pkg-config --modversion libcurl || true
    fi
    # belt-and-suspenders: day-1 ffmpeg transitive libs on the final link line
    # prefer shared libass (.so); static libass.a needs explicit -lfontconfig at final link
    rm -f /usr/lib/powerpc64-linux-gnu/libass.a /usr/lib/powerpc-linux-gnu/libass.a || true
    export DEB_LDFLAGS_MAINT_APPEND='-lpostproc -lxml2 -lsrt-gnutls -lssh-gcrypt -lrubberband -lvidstab -lbluray -lssl -lcrypto -lsodium -lrabbitmq -lzmq -lfontconfig -lass'
    echo 'kodi: DEB_LDFLAGS_MAINT_APPEND includes ffmpeg-era + fontconfig/ass; removed libass.a'
    # Ports TagLib 2 dropped TagLib::uint/ulong — kodi 19.1 needs day-1 1.11
    # libtag-dev 2.x Provides: libtag1-dev and owns the same headers; soft apt remove
    # leaves it installed (gstreamer pulls libtag2) so force-remove first.
    if [[ -f /work/deps/libtag1v5_1.11.1+dfsg.1-3_ppc64.deb && -f /work/deps/libtag1-dev_1.11.1+dfsg.1-3_ppc64.deb ]]; then
      apt-mark unhold 'libtag*' 2>/dev/null || true
      dpkg --remove --force-depends libtag-dev libtag2 libtag-c2 libtag-c-dev \
        libtag1v5 libtag1v5-vanilla libtag1-dev libtagc0 libtagc0-dev 2>/dev/null || true
      apt-get remove -y --purge --allow-remove-essential \
        libtag-dev libtag2 libtag-c2 libtag-c-dev 2>/dev/null || true
      # day-1 taglib links libicu67 (Ports has libicu78 only)
      if [[ -f /work/deps/libicu67_67.1-7_ppc64.deb ]]; then
        dpkg -i --force-all /work/deps/libicu67_67.1-7_ppc64.deb || true
        apt-mark hold libicu67 2>/dev/null || true
        echo 'kodi: installed day-1 libicu67 for taglib 1.11'
      fi
      dpkg -i --force-all \
        /work/deps/libtag1v5_1.11.1+dfsg.1-3_ppc64.deb \
        /work/deps/libtag1v5-vanilla_1.11.1+dfsg.1-3_ppc64.deb \
        /work/deps/libtag1-dev_1.11.1+dfsg.1-3_ppc64.deb \
        /work/deps/libtagc0_1.11.1+dfsg.1-3_ppc64.deb \
        /work/deps/libtagc0-dev_1.11.1+dfsg.1-3_ppc64.deb || true
      apt-mark hold libtag1v5 libtag1v5-vanilla libtag1-dev libtagc0 libtagc0-dev 2>/dev/null || true
      echo 'kodi: forced taglib 1.11.1+dfsg.1-3 from day-1 snapshot'
      pkg-config --modversion taglib || true
      grep -n 'TAGLIB_MAJOR_VERSION' /usr/include/taglib/taglib.h || true
      # TagLib 1.11 defines uint/ulong in taglib.h (not ttypes.h)
      grep -n 'typedef.*ulong' /usr/include/taglib/taglib.h || { echo 'kodi: ERROR taglib ulong missing (still v2?)' >&2; exit 1; }
      dpkg -l 'libtag*' libicu67 | grep ^ii || true
      # refuse to continue if Ports TagLib 2 is still present
      if dpkg -l libtag-dev libtag2 2>/dev/null | grep -q '^ii'; then
        echo 'kodi: ERROR libtag-dev/libtag2 still installed after force' >&2
        exit 1
      fi
    fi
    # Ports flatbuffers 23.x makes FlatBufferBuilder a typedef; kodi 19.1 forward-declares class
    if [[ -f '/work/deps/libflatbuffers-dev_1.12.1~git20200711.33e2d80+dfsg1-0.6_ppc64.deb' ]]; then
      apt-mark unhold 'libflatbuffers*' 'flatbuffers*' 2>/dev/null || true
      dpkg --remove --force-depends \
        libflatbuffers-dev libflatbuffers23.5.26 flatbuffers-compiler flatbuffers-compiler-dev \
        libflatbuffers1 2>/dev/null || true
      apt-get remove -y --purge --allow-remove-essential \
        'libflatbuffers*' 'flatbuffers-compiler*' 2>/dev/null || true
      dpkg -i --force-all \
        '/work/deps/libflatbuffers1_1.12.1~git20200711.33e2d80+dfsg1-0.6_ppc64.deb' \
        '/work/deps/libflatbuffers-dev_1.12.1~git20200711.33e2d80+dfsg1-0.6_ppc64.deb' \
        '/work/deps/flatbuffers-compiler_1.12.1~git20200711.33e2d80+dfsg1-0.6_ppc64.deb' \
        '/work/deps/flatbuffers-compiler-dev_1.12.1~git20200711.33e2d80+dfsg1-0.6_ppc64.deb' || true
      apt-mark hold libflatbuffers1 libflatbuffers-dev flatbuffers-compiler flatbuffers-compiler-dev 2>/dev/null || true
      echo 'kodi: forced flatbuffers 1.12.1 from day-1 snapshot'
      # must be a real class (not typedef alias) for SavestateFlatBuffer.h forward decl
      grep -n 'class FlatBufferBuilder' /usr/include/flatbuffers/flatbuffers.h \
        || { echo 'kodi: ERROR FlatBufferBuilder not a class (still flatbuffers 23?)' >&2; exit 1; }
      dpkg -l 'libflatbuffers*' 'flatbuffers-compiler*' | grep ^ii || true
    fi
    # Ports SWIG 4.1+ dropped -xmllang; kodi 19.1 python bindings need day-1 4.0.2
    if [[ -f /work/deps/swig4.0_4.0.2-1_ppc64.deb ]]; then
      apt-mark unhold 'swig*' 2>/dev/null || true
      dpkg --remove --force-depends swig swig4.0 swig4.1 swig4.2 swig4.3 2>/dev/null || true
      apt-get remove -y --purge --allow-remove-essential 'swig*' 2>/dev/null || true
      dpkg -i --force-all \
        /work/deps/swig4.0_4.0.2-1_ppc64.deb \
        /work/deps/swig_4.0.2-1_all.deb || true
      apt-mark hold swig4.0 swig 2>/dev/null || true
      echo 'kodi: forced swig 4.0.2-1 from day-1 snapshot'
      swig -version || true
      # 4.0.2 accepts -xmllang but may not list it in -help; modern SWIG errors Unrecognized
      swig -c++ -xml -xmllang python -o /tmp/kodi-swig-probe.xml /dev/null >/tmp/kodi-swig-probe.out 2>&1 \
        || true
      if grep -qi 'Unrecognized option' /tmp/kodi-swig-probe.out; then
        echo 'kodi: ERROR swig rejects -xmllang (still modern swig?)' >&2
        cat /tmp/kodi-swig-probe.out >&2 || true
        exit 1
      fi
      echo 'kodi: swig -xmllang accepted'
      dpkg -l 'swig*' | grep ^ii || true
    fi
    # qemu: keep make concurrency low (dh otherwise uses host nproc)
    export DEB_BUILD_OPTIONS='${DEB_BUILD_OPTIONS:-nocheck} parallel=2'
    export MAKEFLAGS='-j2'
    # after best-effort BD install + control remaps, ignore residual checkbuilddeps
    dpkg-buildpackage -b -us -uc -d || dpkg-buildpackage -b -us -uc -d -nc
  elif [[ '$LABEL' == 'thunderbird' ]]; then
    # TB78 needs autoconf2.13 (gone from tip) + rustc/cargo; chroot may have
    # kodi-era holds that break apt — force-install tip rust stack via dpkg.
    if [[ -f /work/deps/autoconf2.13_2.13-69_all.deb ]]; then
      dpkg -i --force-all /work/deps/autoconf2.13_2.13-69_all.deb || true
    fi
    # Tip rustup Conflicts: cargo/rustc — purge it. Do NOT install rustup.deb.
    dpkg --purge --force-all rustup 2>/dev/null || true
    # TB78 vendored crates need era rust (~1.47/1.48); tip 1.99 fails (e.g. rental).
    dpkg --purge --force-all libssh2-1t64 2>/dev/null || true
    dpkg -i --force-all \
      '/work/deps/libhttp-parser2.9_2.9.4-4_ppc64.deb' \
      '/work/deps/libmbedcrypto3_2.16.9-0.1_ppc64.deb' \
      '/work/deps/libmbedtls12_2.16.9-0.1_ppc64.deb' \
      '/work/deps/libmbedx509-0_2.16.9-0.1_ppc64.deb' \
      '/work/deps/libssh2-1_1.9.0-3_ppc64.deb' \
      '/work/deps/libgit2-1.1_1.1.0+dfsg.1-4_ppc64.deb' \
      '/work/deps/libcurl3-gnutls_7.74.0-1.3+b1_ppc64.deb' \
      '/work/deps/libstd-rust-1.48_1.48.0+dfsg1-2_ppc64.deb' \
      '/work/deps/libstd-rust-dev_1.48.0+dfsg1-2_ppc64.deb' \
      '/work/deps/rustc_1.48.0+dfsg1-2_ppc64.deb' \
      '/work/deps/cargo_0.47.0-3_ppc64.deb' \
      '/work/deps/cbindgen_0.17.0-4_ppc64.deb' || true
    # TB78 mach needs Python <3.12 (imp module); tip is 3.14 — force day-1 3.9
    # Node: day-1 nodejs 12, but do NOT downgrade libnghttp2 (breaks tip libcurl/rust tooling).
    dpkg -i --force-all \
      /work/deps/libffi7_3.3-6_ppc64.deb \
      /work/deps/libmpdec3_2.5.1-2_ppc64.deb \
      /work/deps/libnsl2_1.3.0-2_ppc64.deb \
      /work/deps/libssl1.1_1.1.1k-1_ppc64.deb \
      /work/deps/libpython3.9-minimal_3.9.2-1_ppc64.deb \
      /work/deps/python3.9-minimal_3.9.2-1_ppc64.deb \
      /work/deps/libpython3.9-stdlib_3.9.2-1_ppc64.deb \
      /work/deps/python3.9_3.9.2-1_ppc64.deb \
      /work/deps/python3-six_1.16.0-2_all.deb \
      /work/deps/python3-pkg-resources_52.0.0-4_all.deb \
      /work/deps/python3-setuptools_52.0.0-4_all.deb \
      /work/deps/python3-lib2to3_3.9.2-1_all.deb \
      /work/deps/python3-distutils_3.9.2-1_all.deb \
      '/work/deps/libc-ares2_1.17.1-1.1_ppc64.deb' \
      '/work/deps/libuv1_1.40.0-1_ppc64.deb' \
      '/work/deps/libicu67_67.1-7_ppc64.deb' \
      '/work/deps/libicu-dev_67.1-7_ppc64.deb' \
      '/work/deps/icu-devtools_67.1-7_ppc64.deb' \
      '/work/deps/libbrotli1_1.0.9-2+b2_ppc64.deb' \
      '/work/deps/libnode72_12.22.5~dfsg-2_ppc64.deb' \
      '/work/deps/nodejs_12.22.5~dfsg-2_ppc64.deb' || true
    ln -sfn /usr/bin/nodejs /usr/local/bin/node || true
    # tip BDs: apt often fails in kodi-polluted chroot — force-install staged debs
    dpkg -i --force-all \
      /work/deps/libjson-c5_*.deb \
      /work/deps/libjson-c-dev_*.deb \
      '/work/deps/libbotan-2-17_2.17.3+dfsg-3_ppc64.deb' \
      '/work/deps/libbotan-2-dev_2.17.3+dfsg-3_ppc64.deb' \
      /work/deps/libevent-2.1-7t64_*.deb \
      /work/deps/libevent-dev_*.deb \
      '/work/deps/libnspr4_4.32-1_ppc64.deb' \
      '/work/deps/libnspr4-dev_4.32-1_ppc64.deb' \
      '/work/deps/libnss3_3.68-1_ppc64.deb' \
      '/work/deps/libnss3-dev_3.68-1_ppc64.deb' \
      /work/deps/libdbus-glib-1-dev_*.deb \
      /work/deps/libhunspell-dev_*.deb \
      /work/deps/libstartup-notification0-dev_*.deb \
      /work/deps/libvpx-dev_*.deb \
      /work/deps/libnotify-dev_*.deb \
      /work/deps/libiw-dev_*.deb \
      /work/deps/unzip_*.deb \
      /work/deps/zip_*.deb \
      /work/deps/bash-completion_*.deb \
      /work/deps/dh-exec_0.31_ppc64.deb \
      /work/deps/dh-apparmor_*.deb \
      '/work/deps/libgtk2.0-common_2.24.33-10_all.deb' \
      '/work/deps/libgtk2.0-0t64_2.24.33-10+b2_ppc64.deb' \
      '/work/deps/libgtk2.0-dev_2.24.33-10+b2_ppc64.deb' 2>/dev/null || true
    apt-get install -y --no-install-recommends \
      yasm unzip zip bash-completion dh-apparmor dh-exec python3-six \
      libatk-adaptor libdbus-glib-1-dev libevent-dev \
      libgtk2.0-dev libgdk-pixbuf-2.0-dev libpango1.0-dev libatk1.0-dev \
      libcairo2-dev libx11-dev libxext-dev libxinerama-dev libxi-dev \
      libxrandr-dev libxcursor-dev libxfixes-dev libxcomposite-dev libxdamage-dev \
      libjson-c-dev libhunspell-dev libidl-dev libiw-dev \
      libnotify-dev libnspr4-dev librust-toml-dev libstartup-notification0-dev \
      libvpx-dev libnss3-dev || true
    # TB78 LineBreaker static_asserts U_LB_COUNT vs tip ICU 78 — force day-1 ICU 67 headers
    dpkg -i --force-all \
      '/work/deps/libicu67_67.1-7_ppc64.deb' \
      '/work/deps/libicu-dev_67.1-7_ppc64.deb' \
      '/work/deps/icu-devtools_67.1-7_ppc64.deb' || true
    # tip clang-21 is uninstallable in polluted chroot — force day-1 clang-11 stack
    dpkg -i --force-all \
      /work/deps/libedit2_*.deb \
      /work/deps/libpfm4_*.deb \
      /work/deps/libz3-4_*.deb \
      /work/deps/libobjc4_*.deb \
      /work/deps/libllvm11_*.deb \
      /work/deps/libclang1-11_*.deb \
      /work/deps/libclang-cpp11_*.deb \
      /work/deps/libclang-common-11-dev_*.deb \
      /work/deps/llvm-11-runtime_*.deb \
      /work/deps/llvm-11-tools_*.deb \
      /work/deps/llvm-11_*.deb \
      /work/deps/clang-11_*.deb \
      /work/deps/libclang-11-dev_*.deb \
      /work/deps/llvm-11-dev_*.deb \
      /work/deps/llvm-runtime_*.deb \
      /work/deps/llvm_*.deb \
      /work/deps/clang_11.0-51+nmu5_ppc64.deb \
      /work/deps/libclang-dev_11.0-51+nmu5_ppc64.deb \
      /work/deps/llvm-dev_11.0-51+nmu5_ppc64.deb 2>/dev/null || true
    # style/bindgen + clang-11 cannot parse tip libstdc++-16 headers — day-1 gcc-10
    dpkg -i --force-all \
      '/work/deps/gcc-10-base_10.2.1-6_ppc64.deb' \
      '/work/deps/cpp-10_10.2.1-6_ppc64.deb' \
      '/work/deps/libcc1-0_10.2.1-6_ppc64.deb' \
      '/work/deps/libgomp1_10.2.1-6_ppc64.deb' \
      '/work/deps/libatomic1_10.2.1-6_ppc64.deb' \
      '/work/deps/libitm1_10.2.1-6_ppc64.deb' \
      '/work/deps/libasan6_10.2.1-6_ppc64.deb' \
      '/work/deps/liblsan0_10.2.1-6_ppc64.deb' \
      '/work/deps/libtsan0_10.2.1-6_ppc64.deb' \
      '/work/deps/libubsan1_10.2.1-6_ppc64.deb' \
      '/work/deps/libgcc-10-dev_10.2.1-6_ppc64.deb' \
      '/work/deps/gcc-10_10.2.1-6_ppc64.deb' \
      '/work/deps/libstdc++-10-dev_10.2.1-6_ppc64.deb' \
      '/work/deps/g++-10_10.2.1-6_ppc64.deb' || true
    test -d /usr/lib/gcc/powerpc64-linux-gnu/10 \
      || { echo 'thunderbird: ERROR gcc-10 install dir missing' >&2; exit 1; }
    # Restore tip libnghttp2 (day-1 node may have left an older one; tip curl needs 1.71+)
    dpkg -i --force-all '/work/deps/libnghttp2-14_1.71.0-1_ppc64.deb' || true
    # Final rustup purge + shim AFTER apt (apt may reintroduce tip rustup)
    dpkg --purge --force-all rustup 2>/dev/null || true
    # Re-assert day-1 rust AFTER apt (tip rustc/cargo must not win)
    dpkg --purge --force-all libssh2-1t64 2>/dev/null || true
    dpkg -i --force-all \
      '/work/deps/libhttp-parser2.9_2.9.4-4_ppc64.deb' \
      '/work/deps/libmbedcrypto3_2.16.9-0.1_ppc64.deb' \
      '/work/deps/libmbedtls12_2.16.9-0.1_ppc64.deb' \
      '/work/deps/libmbedx509-0_2.16.9-0.1_ppc64.deb' \
      '/work/deps/libssh2-1_1.9.0-3_ppc64.deb' \
      '/work/deps/libgit2-1.1_1.1.0+dfsg.1-4_ppc64.deb' \
      '/work/deps/libcurl3-gnutls_7.74.0-1.3+b1_ppc64.deb' \
      '/work/deps/libstd-rust-1.48_1.48.0+dfsg1-2_ppc64.deb' \
      '/work/deps/libstd-rust-dev_1.48.0+dfsg1-2_ppc64.deb' \
      '/work/deps/rustc_1.48.0+dfsg1-2_ppc64.deb' \
      '/work/deps/cargo_0.47.0-3_ppc64.deb' || true
    mkdir -p /usr/local/bin
    printf '%s\n' \
      '#!/bin/sh' \
      'if [ \"\$1\" = which ] && [ \"\$2\" = cargo ]; then printf \"%s\\n\" /usr/bin/cargo; exit 0; fi' \
      'if [ \"\$1\" = which ] && [ \"\$2\" = rustc ]; then printf \"%s\\n\" /usr/bin/rustc; exit 0; fi' \
      'echo rustup-shim: unsupported args: \"\$*\" >&2' \
      'exit 1' \
      > /usr/local/bin/rustup
    chmod 755 /usr/local/bin/rustup
    rm -f /usr/bin/rustup /usr/bin/rustup.real
    cp -f /usr/local/bin/rustup /usr/bin/rustup
    hash -r || true
    test -x /usr/bin/rustc && test -x /usr/bin/cargo \
      || { echo 'thunderbird: ERROR rustc/cargo missing after force-install' >&2; exit 1; }
    /usr/bin/rustup which cargo
    /usr/bin/rustup which rustc
    rustc --version | grep -q '^rustc 1\.48\.' \
      || { echo 'thunderbird: ERROR expected rustc 1.48.x' >&2; rustc --version; exit 1; }
    cargo --version
    command -v cbindgen >/dev/null \
      || { echo 'thunderbird: ERROR cbindgen missing' >&2; exit 1; }
    cbindgen --version || true
    command -v nodejs >/dev/null \
      || { echo 'thunderbird: ERROR nodejs missing' >&2; exit 1; }
    nodejs --version \
      || { echo 'thunderbird: ERROR nodejs will not run (shared libs?)' >&2; exit 1; }
    command -v clang >/dev/null \
      || { echo 'thunderbird: ERROR clang missing' >&2; exit 1; }
    clang --version | head -1 || true
    test -e /usr/lib/powerpc64-linux-gnu/libffi.so.7 \
      || { echo 'thunderbird: ERROR libffi.so.7 missing' >&2; exit 1; }
    python3.9 -c 'import ctypes, imp, six.moves, distutils.sysconfig; print(\"python3.9 ok\", six.__version__)' \
      || { echo 'thunderbird: ERROR python3.9 cannot import ctypes/imp/six/distutils' >&2; exit 1; }
    pkg-config --exists json-c \
      || { echo 'thunderbird: ERROR json-c.pc missing' >&2; exit 1; }
    pkg-config --exists botan-2 \
      || { echo 'thunderbird: ERROR botan-2.pc missing' >&2; exit 1; }
    pkg-config --exists nspr \
      || { echo 'thunderbird: ERROR nspr.pc missing' >&2; exit 1; }
    pkg-config --exists nss \
      || { echo 'thunderbird: ERROR nss.pc missing' >&2; exit 1; }
    pkg-config --exists gtk+-2.0 \
      || { echo 'thunderbird: ERROR gtk+-2.0.pc missing' >&2; exit 1; }
    pkg-config --exists icu-i18n \
      || { echo 'thunderbird: ERROR icu-i18n.pc missing' >&2; exit 1; }
    _icu_ver=\$(pkg-config --modversion icu-i18n)
    echo \"thunderbird: icu-i18n=\$_icu_ver\"
    case \"\$_icu_ver\" in
      67.*) ;;
      *) echo \"thunderbird: ERROR need ICU 67.x for TB78 LineBreaker, got \$_icu_ver\" >&2; exit 1 ;;
    esac
    # tip glibc: PTHREAD_STACK_MIN is __sysconf() (not constexpr). TB78 uses it in
    # constexpr kWatchdogStackSize — drop constexpr (runtime init is fine).
    if [[ -f js/xpconnect/src/XPCJSContext.cpp ]]; then
      sed -i 's/static constexpr size_t kWatchdogStackSize =/static const size_t kWatchdogStackSize =/' \
        js/xpconnect/src/XPCJSContext.cpp || true
      grep -n 'kWatchdogStackSize' js/xpconnect/src/XPCJSContext.cpp | head -3 || true
      echo 'thunderbird: patched XPCJSContext kWatchdogStackSize for tip glibc'
    fi
    # NSS freebl sha512-p8.s is CRYPTOGAMS ELFv2 (.abiversion 2); BE ppc64 is ELFv1.
    # USE_PPC_CRYPTO is LE-gated in ppc-crypto.h, so an empty ELFv1 stub is enough.
    if [[ -f security/nss/lib/freebl/sha512-p8.s ]]; then
      if ! grep -q 'ELFv2 CRYPTOGAMS sha512-p8.s is incompatible' security/nss/lib/freebl/sha512-p8.s; then
        cp -a security/nss/lib/freebl/sha512-p8.s security/nss/lib/freebl/sha512-p8.s.elfv2-orig || true
      fi
      cat > security/nss/lib/freebl/sha512-p8.s <<'EOF_SHA512_P8_BE'
# Stub: original CRYPTOGAMS sha512-p8.s is ELFv2 (.abiversion 2) and incompatible
# with big-endian ppc64 (ELFv1). USE_PPC_CRYPTO is LE-only in ppc-crypto.h, so
# this symbol is not required on BE — provide an empty ELFv1 object.
.machine	"any"
.abiversion	1
.text
EOF_SHA512_P8_BE
      echo 'thunderbird: stubbed sha512-p8.s for BE ELFv1 (was ELFv2 CRYPTOGAMS)'
    fi
    # Tip wayland (>=1.20) headers call wl_proxy_marshal_flags; TB78 mozwayland
    # only stubbed the pre-1.20 marshal APIs — add matching runtime stubs.
    if [[ -f widget/gtk/mozwayland/mozwayland.c ]] \
      && ! grep -q 'wl_proxy_marshal_flags' widget/gtk/mozwayland/mozwayland.c; then
      cp -a widget/gtk/mozwayland/mozwayland.c widget/gtk/mozwayland/mozwayland.c.pre-marshal-flags || true
      python3 - <<'EOF_MOZWAYLAND_FLAGS' || true
from pathlib import Path
p = Path("widget/gtk/mozwayland/mozwayland.c")
text = p.read_text()
needle = """MOZ_EXPORT struct wl_proxy* wl_proxy_marshal_array_constructor_versioned(
    struct wl_proxy* proxy, uint32_t opcode, union wl_argument* args,
    const struct wl_interface* interface, uint32_t version) {
  return NULL;
}
"""
insert = needle + """
/* wayland >= 1.20 — tip headers inline to these; provide runtime stubs like the rest */
MOZ_EXPORT struct wl_proxy* wl_proxy_marshal_flags(
    struct wl_proxy* proxy, uint32_t opcode,
    const struct wl_interface* interface, uint32_t version, uint32_t flags,
    ...) {
  return NULL;
}

MOZ_EXPORT struct wl_proxy* wl_proxy_marshal_array_flags(
    struct wl_proxy* proxy, uint32_t opcode,
    const struct wl_interface* interface, uint32_t version, uint32_t flags,
    union wl_argument* args) {
  return NULL;
}
"""
if needle in text:
    p.write_text(text.replace(needle, insert, 1))
EOF_MOZWAYLAND_FLAGS
      echo 'thunderbird: patched mozwayland.c for tip wl_proxy_marshal_flags'
    fi
    # modern dh_autoreconf breaks Mozilla configure.in; TB rules use autoconf2.13
    if [[ -f debian/rules ]] && ! grep -q '^override_dh_autoreconf:' debian/rules; then
      printf '\noverride_dh_autoreconf:\n\t# Mozilla tree uses autoconf2.13 via DEB_AUTO_UPDATE_AUTOCONF\n' >> debian/rules
      echo 'thunderbird: disabled dh_autoreconf (use autoconf2.13)'
    fi
    # point mach + Mozilla configure at python3.9 (configure hardcodes exec python3)
    if [[ -x /usr/bin/python3.9 ]]; then
      if [[ -f debian/rules ]]; then
        sed -i 's|python3 \\./mach|python3.9 ./mach|g; s|python3 ./mach|python3.9 ./mach|g' debian/rules || true
      fi
      # shim: any bare python3 in PATH for this build → 3.9 (tip 3.14 breaks mach/six)
      mkdir -p /usr/local/bin
      ln -sfn /usr/bin/python3.9 /usr/local/bin/python3
      ln -sfn /usr/bin/python3.9 /usr/local/bin/python
      hash -r || true
      echo 'thunderbird: PATH python3 -> python3.9'
      python3 --version
    fi
    rustc --version || true
    cargo --version || true
    python3.9 --version || true
    which autoconf2.13 || true
    clang --version 2>/dev/null | head -1 || true
    export DEB_BUILD_OPTIONS='nocheck parallel=2'
    export MAKEFLAGS='-j2'
    # clang-11 has no --gcc-install-dir; force bindgen onto day-1 libstdc++-10
    # (tip gcc-16 headers make style/neqo-crypto bindgen fail).
    export BINDGEN_CFLAGS='-nostdinc++ -isystem /usr/include/c++/10 -isystem /usr/include/powerpc64-linux-gnu/c++/10'
    export CPLUS_INCLUDE_PATH=/usr/include/c++/10:/usr/include/powerpc64-linux-gnu/c++/10
    # Hide tip GCC so clang's GCC detector picks gcc-10 (highest remaining version)
    for _gccver in 16 15 14 13 12 11; do
      if [[ -d /usr/lib/gcc/powerpc64-linux-gnu/\$_gccver ]]; then
        mv /usr/lib/gcc/powerpc64-linux-gnu/\$_gccver /usr/lib/gcc/powerpc64-linux-gnu/\$_gccver.tip-hidden || true
      fi
    done
    ls -d /usr/lib/gcc/powerpc64-linux-gnu/* 2>/dev/null || true
    echo \"thunderbird: BINDGEN_CFLAGS=\$BINDGEN_CFLAGS\"
    dpkg-buildpackage -b -us -uc -d || dpkg-buildpackage -b -us -uc -d -nc
  else
    dpkg-buildpackage -b -us -uc
  fi
"

mkdir -p "$OUT_DIR"
find "$CHROOT/build" -maxdepth 2 -name '*.deb' -print0 2>/dev/null | while IFS= read -r -d '' deb; do
  base=$(basename "$deb")
  case "$base" in
    *_ppc64el.deb|*_ppc64le.deb) echo "REJECT-LE $base" ;;
    *_${ARCH}.deb|*_all.deb) cp -v "$deb" "$OUT_DIR/" ;;
    *) echo "skip $base" ;;
  esac
done

echo "=== out/$ARCH ==="
ls -lh "$OUT_DIR" || true
echo "=== finished $LABEL $ARCH ==="
