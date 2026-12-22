# FINAL-GAP active history (parity track)

Working gap for **day-1 bullseye BE parity**. Chromium/Qt WebEngine and Snipe-branded packages are **excluded on purpose** — do not broker WebEngine until this track is ~closed.

- Filtered from: `FINAL-GAP.tsv`
- **Active packages:** 78
- With a usable bullseye-era stand-in/related package: **58**
- No real bullseye leaf (new stack / Intel-only / post-bullseye): **20**
- Machine table: [`FINAL-GAP-ACTIVE-HISTORY.tsv`](FINAL-GAP-ACTIVE-HISTORY.tsv)
- Gap-only list: [`FINAL-GAP-ACTIVE.tsv`](FINAL-GAP-ACTIVE.tsv)

## Excluded (deferred)

| Package | Why |
|---------|-----|
| `libqt6webengine*` / `qml6-module-qtwebengine` | Chromium engine — historically a PPC shitshow; last |
| `snipe-browser`, `snipeoffice`, `snipeos-branding`, `snipeos13d-desktop` | Snipe private — see `SNIPE-BRANDED-GAP.md` |

## Columns

- **first_seen:** first time this *exact* binary name appeared on snapshot.debian.org
- **bullseye_equivalent:** what bullseye actually shipped in the same family (SONAME/src predecessor), curated where heuristics lie

## Table

| Package | Trixie | First seen | First ver | Bullseye equivalent |
|---------|--------|------------|-----------|---------------------|
| `firmware-ast` | 20140808-10 | 2021-04-01 | 20140808-1 | firmware-misc-nonfree / linux-firmware era blobs — check firmware-linux-nonfree=20210315-3 |
| `firmware-cirrus` | 20250410-2 | 2024-06-18 | 20230625-3~exp2 | firmware-linux-nonfree=20210315-3 (blob set differed; no dedicated cirrus pkg in bullseye) |
| `firmware-intel-graphics` | 20250410-2 | 2024-06-18 | 20230625-3~exp2 | firmware-misc-nonfree=20210315-3 |
| `firmware-intel-misc` | 20250410-2 | 2024-06-18 | 20230625-3~exp2 | firmware-misc-nonfree=20210315-3 |
| `firmware-marvell-prestera` | 20250410-2 | 2024-06-18 | 20230625-3~exp2 | firmware-misc-nonfree=20210315-3 |
| `firmware-mediatek` | 20250410-2 | 2024-06-18 | 20230625-3~exp2 | firmware-misc-nonfree=20210315-3 |
| `firmware-nvidia-graphics` | 20250410-2 | 2024-06-18 | 20230625-3~exp2 | firmware-nvidia-gsp / firmware-misc-nonfree — nvidia firmware packaging changed |
| `firmware-nvidia-tesla-535-gsp` | 535.274.02-1~deb13u1 | 2025-01-31 | 535.216.01-1 | none — Tesla GSP firmware is post-bullseye leaf |
| `grub-efi-amd64-unsigned` | 2.12-9+deb13u2 | 2024-04-25 | 2.12-3 | grub-efi-amd64=2.04-20 (amd64-only boot; not meaningful on Power) |
| `kde-style-breeze-qt5` | 4:6.3.5-1 | 2025-01-07 | 4:6.2.5-1 | kde-style-breeze=4:5.20.5-4 (src:breeze) — Qt5 breeze style |
| `libabsl20240722` | 20240722.0-4 | 2024-09-04 | 20240722.0-1 | none — standalone abseil LTS package post-bullseye |
| `libarmadillo14` | 1:14.2.3+dfsg-1+b1 | 2024-07-09 | 1:14.0.1+dfsg-1 | libarmadillo10=1:10.1.2+dfsg-5 (src:armadillo) |
| `libboost-filesystem1.83.0` | 1.83.0-4.2 | 2023-10-19 | 1.83.0-1~exp1 | libboost-filesystem1.74.0=1.74.0-9 (src:boost1.74) |
| `libboost-iostreams1.83.0` | 1.83.0-4.2 | 2023-10-19 | 1.83.0-1~exp1 | libboost-iostreams1.74.0=1.74.0-9 (src:boost1.74) |
| `libboost-locale1.83.0` | 1.83.0-4.2 | 2023-10-19 | 1.83.0-1~exp1 | libboost-locale1.74.0=1.74.0-9 (src:boost1.74) |
| `libboost-thread1.83.0` | 1.83.0-4.2 | 2023-10-19 | 1.83.0-1~exp1 | libboost-thread1.74.0=1.74.0-9 (src:boost1.74) |
| `libdcmtk19` | 3.6.9-5+deb13u3 | 2025-01-30 | 3.6.9-1 | libdcmtk15=3.6.5-1 (src:dcmtk) |
| `libdisplay-info2` | 0.2.0-2 | 2024-07-19 | 0.2.0-1 | none — libdisplay-info post-bullseye |
| `libdnnl3.6` | 3.7.2+ds-2 | 2025-01-25 | 3.7~pc+ds-1~exp3 | none — oneDNN/dnnl not in bullseye as libdnnl |
| `libembree4-4` | 4.3.3+dfsg-1 | 2023-07-04 | 4.1.0+dfsg-1 | libembree3-3=3.12.1+dfsg-1 (src:embree) |
| `libfishcamp1t64` | 1.2+20220607003151-3 | 2024-06-05 | 1.2+20220607003151-2 | none |
| `libfm-qt6-15` | 2.1.0-1+b1 | 2024-12-04 | 2.1.0-1~exp1 | libfm-qt8=0.16.0-3 / libfm-qt5 (Qt5 libfm-qt) |
| `libgdal36` | 3.10.3+dfsg-1 | 2024-10-15 | 3.10.0~beta1+dfsg-1~exp1 | libgdal28=3.2.2+dfsg-2 (src:gdal) |
| `libgeos3.13.1` | 3.13.1-1 | 2025-03-05 | 3.13.1-1~exp1 | libgeos-3.9.0=3.9.0-1 (src:geos) |
| `libgnome-games-support-2-4` | 2.0.1-1+b1 | 2023-11-22 | 2.0.0-1 | libgnome-games-support-1-3=1.8.0-1 |
| `libgprofng0` | 2.44-3 | 2022-05-04 | 2.38.50.20220503-1 | none in bullseye — gprofng arrived with binutils 2.40+ |
| `libhwasan0` | 14.2.0-19 | 2020-12-14 | 11-20201208-1 | none useful on Power — HWASAN is AArch64/x86 sanitizer runtime |
| `libicu76` | 76.1-4 | 2024-10-05 | 76.1~rc-1 | libicu67=67.1-7 (src:icu) |
| `libigdgmm12` | 22.7.2+ds1-1 | 2021-12-23 | 22.0.0+ds1-1 | none useful on Power — Intel graphics memory manager |
| `libimath-3-1-29t64` | 3.1.12-1+b3 | 2024-02-18 | 3.1.9-3.1~exp1 | none as Imath — bullseye OpenEXR used IlmBase (libilmbase25) |
| `libjim0.83` | 0.83-2 | 2024-09-27 | 0.83-1 | libjim0.79=0.79+dfsg0-2 (src:jimtcl) |
| `libllvm19` | 1:19.1.7-3+b1 | 2024-01-26 | 1:19~++20240125092523+41fe98a6e7e5-1~exp1 | libllvm11=1:11.0.1-2 (src:llvm-toolchain-11) |
| `libntfs-3g89t64` | 1:2022.10.3-5+deb13u3 | 2024-02-06 | 1:2022.10.3-1.1~exp1 | libntfs-3g88=1:2017.3.23AR.3-4 (src:ntfs-3g) |
| `libonnxruntime1.21` | 1.21.0+dfsg-1 | 2025-03-11 | 1.21.0+dfsg-1~exp1 | none in bullseye |
| `libopencolorio2.1t64` | 2.1.3+dfsg-1.2 | 2024-02-04 | 2.1.3+dfsg-1.1~exp1 | libopencolorio1v5=1.1.1~dfsg0-7 (src:opencolorio) |
| `libopenexr-3-1-30` | 3.1.13-2 | 2021-12-02 | 3.1.3-1 | libopenexr25=2.5.4-2 (src:openexr) |
| `libopenvdb10.0t64` | 10.0.1-2.3+b1 | 2024-02-06 | 10.0.1-2.1~exp1 | libopenvdb7.1=7.1.0-2 (src:openvdb) |
| `liborcus-0.18-0` | 0.19.2-6+b1 | 2023-01-27 | 0.18.0-1 | liborcus-0.16-0=0.16.1-3 (src:liborcus) |
| `liborcus-parser-0.18-0` | 0.19.2-6+b1 | 2023-01-27 | 0.18.0-1 | liborcus-parser-0.16-0=0.16.1-3 (src:liborcus) |
| `libperl5.40` | 5.40.1-6+deb13u1 | 2024-06-04 | 5.40.0~rc1-1 | libperl5.32=5.32.1-4 (src:perl) |
| `libplasma6` | 6.3.5-1 | 2024-07-12 | 6.1.0-1 | libkf5plasma5=5.78.0-3 (KF5 Plasma) — Plasma 6 is post-bullseye |
| `libplasmaactivities6` | 6.3.4-1 | 2024-06-28 | 6.0.90-1 | none Plasma6 — KF5 activities: libkf5activities5=5.78.0-2 |
| `libplasmaquick6` | 6.3.5-1 | 2024-07-12 | 6.1.0-1 | libkf5plasmaquick5=5.78.0-3 |
| `libplist-2.0-4` | 2.6.0-2+b1 | 2023-07-26 | 2.3.0-1~exp1 | libplist3=2.2.0-6 (src:libplist) |
| `libpoppler-cpp2` | 25.03.0-5+deb13u4 | 2025-01-16 | 25.01.0-1 | libpoppler-cpp0v5=20.09.0-3.1 (src:poppler) |
| `libpoppler147` | 25.03.0-5+deb13u4 | 2025-03-05 | 25.03.0-1 | libpoppler102=20.09.0-3.1 (src:poppler) |
| `libproc2-0` | 2:4.0.4-9 | 2022-10-17 | 2:4.0.1~rc3-1 | libprocps8=2:3.3.17-5 (src:procps) |
| `libpython3.13` | 3.13.5-2+deb13u5 | 2024-05-06 | 3.13.0~a6-1 | libpython3.9=3.9.2-1 (src:python3.9) |
| `libpython3.13-dev` | 3.13.5-2+deb13u5 | 2024-05-06 | 3.13.0~a6-1 | libpython3.9-dev=3.9.2-1 (src:python3.9) |
| `libpython3.13-minimal` | 3.13.5-2+deb13u5 | 2024-05-06 | 3.13.0~a6-1 | libpython3.9-minimal=3.9.2-1 (src:python3.9) |
| `libpython3.13-stdlib` | 3.13.5-2+deb13u5 | 2024-05-06 | 3.13.0~a6-1 | libpython3.9-stdlib=3.9.2-1 (src:python3.9) |
| `libqmobipocket6-2` | 4:25.04.0-1 | 2024-05-03 | 4:24.02.2-1 | libqmobipocket2=4:20.12.0-1 |
| `libqt6bodymovin6` | 6.8.2-2 | 2021-11-19 | 6.2.1-1 | none — Qt6 Lottie/Bodymovin; bullseye was Qt5 era |
| `librav1e0.7` | 0.7.1-9+b2 | 2024-07-15 | 0.7.1-3 | none — rav1e not packaged in bullseye |
| `libreiserfscore0t64` | 1:3.6.27-9 | 2024-02-04 | 1:3.6.27-7.1~exp1 | libreiserfscore0=1:3.6.27-4 (src:reiserfsprogs) |
| `libsbig4t64` | 4.9.9-7 | 2024-02-03 | 4.9.9-4.1~exp1 | none |
| `libsframe1` | 2.44-3 | 2023-07-02 | 2.40.50.20230630-1 | none in bullseye — SFrame support arrived with binutils 2.40+ (bookworm) |
| `libsoup-2.4-1` | 2.74.3-10.1 | 2024-02-25 | 2.74.3-3.1~exp3 | libsoup2.4-1=2.72.0-2 (src:libsoup2.4) |
| `libspdlog1.15` | 1:1.15.2+ds-2 | 2025-01-05 | 1:1.15.0+ds-1~exp1 | libspdlog1=1:1.8.1+ds-2.1 (src:spdlog) |
| `libtheoradec1` | 1.2.0~alpha1+dfsg-6 | 2024-12-30 | 1.2.0~alpha1+dfsg-1 | libtheora0=1.1.1+dfsg.1-15 (src:libtheora) — dec/enc split is newer packaging |
| `libtheoraenc1` | 1.2.0~alpha1+dfsg-6 | 2024-12-30 | 1.2.0~alpha1+dfsg-1 | libtheora0=1.1.1+dfsg.1-15 (src:libtheora) |
| `libvpl2` | 1:2.14.0-1+b1 | 2022-02-19 | 2022.0.4-1 | none useful on Power — Intel oneVPL |
| `libx264-164` | 2:0.164.3108+git31e19f9-2+b1 | 2022-06-12 | 2:0.164.3095+gitbaee400-1 | libx264-160=2:0.160.3011+gitcde9a93-2.1 (src:x264) |
| `libxmlsec1t64-nss` | 1.2.41-1+b1 | 2024-02-03 | 1.2.39-1 | libxmlsec1-nss=1.2.31-1 (src:xmlsec1) |
| `libxnnpack0.20241108` | 0.0~git20241108.4ea82e5-2 | 2025-01-25 | 0.0~git20241108.4ea82e5-1~exp1 | none in bullseye |
| `libze1` | 1.20.6-1 | 2023-01-08 | 1.8.8-1 | none useful on Power — Intel Level Zero |
| `libzxing3` | 2.3.0-4 | 2023-10-23 | 2.1.0-1 | libzxingcore1=1.1.1-2 (src:zxing-cpp) — package rename/soname |
| `linux-image-6.12.116+deb13-amd64` | 6.12.116-1 | 2026-11-08 | 6.12.116-1 | linux-image-5.10.0-*-powerpc/ppc64 family — use Power kernel, not amd64 image |
| `python3.13` | 3.13.5-2+deb13u5 | 2024-05-06 | 3.13.0~a6-1 | python3.9=3.9.2-1 (src:python3.9) |
| `python3.13-dev` | 3.13.5-2+deb13u5 | 2024-05-06 | 3.13.0~a6-1 | python3.9-dev=3.9.2-1 (src:python3.9) |
| `python3.13-minimal` | 3.13.5-2+deb13u5 | 2024-05-06 | 3.13.0~a6-1 | python3.9-minimal=3.9.2-1 (src:python3.9) |
| `python3.13-tk` | 3.13.5-2+deb13u5 | 2024-08-21 | 3.13.0~rc1-2 | python3.9-tk=3.9.2-1 (src:python3.9) |
| `python3.13-venv` | 3.13.5-2+deb13u5 | 2024-05-06 | 3.13.0~a6-1 | python3.9-venv=3.9.2-1 (src:python3.9) |
| `qml6-module-qtquick-nativestyle` | 6.8.2+dfsg-7 | 2021-11-19 | 6.2.1+dfsg-1 | none — Qt6-only module |
| `steam-installer` | 1:1.0.0.83~ds-3 | 2023-01-20 | 1:1.0.0.75+ds-1 | steam=1.0.0.68-1 (contrib) — installer split is newer |
| `steam-libs` | 1:1.0.0.83~ds-3 | 2023-01-20 | 1:1.0.0.75+ds-1 | steam=1.0.0.68-1 |
| `steam-libs-i386` | 1:1.0.0.83~ds-3 | 2023-01-20 | 1:1.0.0.75+ds-1 | steam=1.0.0.68-1 (multiarch i386) |
| `trelby` | 2.4.14 | - | - | none in bullseye |

## Hard / no real bullseye leaf

- `firmware-nvidia-tesla-535-gsp` — first seen 2025-01-31 (`535.216.01-1`) — none — Tesla GSP firmware is post-bullseye leaf
- `libabsl20240722` — first seen 2024-09-04 (`20240722.0-1`) — none — standalone abseil LTS package post-bullseye
- `libdisplay-info2` — first seen 2024-07-19 (`0.2.0-1`) — none — libdisplay-info post-bullseye
- `libdnnl3.6` — first seen 2025-01-25 (`3.7~pc+ds-1~exp3`) — none — oneDNN/dnnl not in bullseye as libdnnl
- `libfishcamp1t64` — first seen 2024-06-05 (`1.2+20220607003151-2`) — none
- `libgprofng0` — first seen 2022-05-04 (`2.38.50.20220503-1`) — none in bullseye — gprofng arrived with binutils 2.40+
- `libhwasan0` — first seen 2020-12-14 (`11-20201208-1`) — none useful on Power — HWASAN is AArch64/x86 sanitizer runtime
- `libigdgmm12` — first seen 2021-12-23 (`22.0.0+ds1-1`) — none useful on Power — Intel graphics memory manager
- `libimath-3-1-29t64` — first seen 2024-02-18 (`3.1.9-3.1~exp1`) — none as Imath — bullseye OpenEXR used IlmBase (libilmbase25)
- `libonnxruntime1.21` — first seen 2025-03-11 (`1.21.0+dfsg-1~exp1`) — none in bullseye
- `libplasmaactivities6` — first seen 2024-06-28 (`6.0.90-1`) — none Plasma6 — KF5 activities: libkf5activities5=5.78.0-2
- `libqt6bodymovin6` — first seen 2021-11-19 (`6.2.1-1`) — none — Qt6 Lottie/Bodymovin; bullseye was Qt5 era
- `librav1e0.7` — first seen 2024-07-15 (`0.7.1-3`) — none — rav1e not packaged in bullseye
- `libsbig4t64` — first seen 2024-02-03 (`4.9.9-4.1~exp1`) — none
- `libsframe1` — first seen 2023-07-02 (`2.40.50.20230630-1`) — none in bullseye — SFrame support arrived with binutils 2.40+ (bookworm)
- `libvpl2` — first seen 2022-02-19 (`2022.0.4-1`) — none useful on Power — Intel oneVPL
- `libxnnpack0.20241108` — first seen 2025-01-25 (`0.0~git20241108.4ea82e5-1~exp1`) — none in bullseye
- `libze1` — first seen 2023-01-08 (`1.8.8-1`) — none useful on Power — Intel Level Zero
- `qml6-module-qtquick-nativestyle` — first seen 2021-11-19 (`6.2.1+dfsg-1`) — none — Qt6-only module
- `trelby` — first seen - (`-`) — none in bullseye

