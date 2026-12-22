# Active stand-in + first-seen backport round

Goal for each active-gap package with a real bullseye equivalent:

1. **Stand-in:** fetch the bullseye-era BE binary (`standin_package=standin_ver`) so bullseye PPC has the old SONAME/name.
2. **Backport:** build the **first-seen** version of the *gap* package name for BE (`first_binary_ver`) so the new name also exists.

Both should end up in the delivery tree.

- Pairs in this round: **52**
- Unique stand-in packages: **47**
- Skipped (no stand-in / not Power-useful): **26**
- Machine list: `active-standin-backport-wanted.tsv`

## Wanted pairs

| Gap package | First-seen ver | Bullseye stand-in |
|-------------|----------------|-------------------|
| `firmware-ast` | `20140808-1` | `firmware-linux-nonfree=20210315-3` |
| `firmware-cirrus` | `20230625-3~exp2` | `firmware-linux-nonfree=20210315-3` |
| `firmware-intel-graphics` | `20230625-3~exp2` | `firmware-misc-nonfree=20210315-3` |
| `firmware-intel-misc` | `20230625-3~exp2` | `firmware-misc-nonfree=20210315-3` |
| `firmware-marvell-prestera` | `20230625-3~exp2` | `firmware-misc-nonfree=20210315-3` |
| `firmware-mediatek` | `20230625-3~exp2` | `firmware-misc-nonfree=20210315-3` |
| `kde-style-breeze-qt5` | `4:6.2.5-1` | `kde-style-breeze=4:5.20.5-4` |
| `libarmadillo14` | `1:14.0.1+dfsg-1` | `libarmadillo10=1:10.1.2+dfsg-5` |
| `libboost-filesystem1.83.0` | `1.83.0-1~exp1` | `libboost-filesystem1.74.0=1.74.0-9` |
| `libboost-iostreams1.83.0` | `1.83.0-1~exp1` | `libboost-iostreams1.74.0=1.74.0-9` |
| `libboost-locale1.83.0` | `1.83.0-1~exp1` | `libboost-locale1.74.0=1.74.0-9` |
| `libboost-thread1.83.0` | `1.83.0-1~exp1` | `libboost-thread1.74.0=1.74.0-9` |
| `libdcmtk19` | `3.6.9-1` | `libdcmtk15=3.6.5-1` |
| `libembree4-4` | `4.1.0+dfsg-1` | `libembree3-3=3.12.1+dfsg-1` |
| `libfm-qt6-15` | `2.1.0-1~exp1` | `libfm-qt8=0.16.0-3` |
| `libgdal36` | `3.10.0~beta1+dfsg-1~exp1` | `libgdal28=3.2.2+dfsg-2` |
| `libgeos3.13.1` | `3.13.1-1~exp1` | `libgeos-3.9.0=3.9.0-1` |
| `libgnome-games-support-2-4` | `2.0.0-1` | `libgnome-games-support-1-3=1.8.0-1` |
| `libicu76` | `76.1~rc-1` | `libicu67=67.1-7` |
| `libjim0.83` | `0.83-1` | `libjim0.79=0.79+dfsg0-2` |
| `libllvm19` | `1:19~++20240125092523+41fe98a6e7e5-1~exp1` | `libllvm11=1:11.0.1-2` |
| `libntfs-3g89t64` | `1:2022.10.3-1.1~exp1` | `libntfs-3g88=1:2017.3.23AR.3-4` |
| `libopencolorio2.1t64` | `2.1.3+dfsg-1.1~exp1` | `libopencolorio1v5=1.1.1~dfsg0-7` |
| `libopenexr-3-1-30` | `3.1.3-1` | `libopenexr25=2.5.4-2` |
| `libopenvdb10.0t64` | `10.0.1-2.1~exp1` | `libopenvdb7.1=7.1.0-2` |
| `liborcus-0.18-0` | `0.18.0-1` | `liborcus-0.16-0=0.16.1-3` |
| `liborcus-parser-0.18-0` | `0.18.0-1` | `liborcus-parser-0.16-0=0.16.1-3` |
| `libperl5.40` | `5.40.0~rc1-1` | `libperl5.32=5.32.1-4` |
| `libplasma6` | `6.1.0-1` | `libkf5plasma5=5.78.0-3` |
| `libplasmaquick6` | `6.1.0-1` | `libkf5plasmaquick5=5.78.0-3` |
| `libplist-2.0-4` | `2.3.0-1~exp1` | `libplist3=2.2.0-6` |
| `libpoppler-cpp2` | `25.01.0-1` | `libpoppler-cpp0v5=20.09.0-3.1` |
| `libpoppler147` | `25.03.0-1` | `libpoppler102=20.09.0-3.1` |
| `libproc2-0` | `2:4.0.1~rc3-1` | `libprocps8=2:3.3.17-5` |
| `libpython3.13` | `3.13.0~a6-1` | `libpython3.9=3.9.2-1` |
| `libpython3.13-dev` | `3.13.0~a6-1` | `libpython3.9-dev=3.9.2-1` |
| `libpython3.13-minimal` | `3.13.0~a6-1` | `libpython3.9-minimal=3.9.2-1` |
| `libpython3.13-stdlib` | `3.13.0~a6-1` | `libpython3.9-stdlib=3.9.2-1` |
| `libqmobipocket6-2` | `4:24.02.2-1` | `libqmobipocket2=4:20.12.0-1` |
| `libreiserfscore0t64` | `1:3.6.27-7.1~exp1` | `libreiserfscore0=1:3.6.27-4` |
| `libsoup-2.4-1` | `2.74.3-3.1~exp3` | `libsoup2.4-1=2.72.0-2` |
| `libspdlog1.15` | `1:1.15.0+ds-1~exp1` | `libspdlog1=1:1.8.1+ds-2.1` |
| `libtheoradec1` | `1.2.0~alpha1+dfsg-1` | `libtheora0=1.1.1+dfsg.1-15` |
| `libtheoraenc1` | `1.2.0~alpha1+dfsg-1` | `libtheora0=1.1.1+dfsg.1-15` |
| `libx264-164` | `2:0.164.3095+gitbaee400-1` | `libx264-160=2:0.160.3011+gitcde9a93-2.1` |
| `libxmlsec1t64-nss` | `1.2.39-1` | `libxmlsec1-nss=1.2.31-1` |
| `libzxing3` | `2.1.0-1` | `libzxingcore1=1.1.1-2` |
| `python3.13` | `3.13.0~a6-1` | `python3.9=3.9.2-1` |
| `python3.13-dev` | `3.13.0~a6-1` | `python3.9-dev=3.9.2-1` |
| `python3.13-minimal` | `3.13.0~a6-1` | `python3.9-minimal=3.9.2-1` |
| `python3.13-tk` | `3.13.0~rc1-2` | `python3.9-tk=3.9.2-1` |
| `python3.13-venv` | `3.13.0~a6-1` | `python3.9-venv=3.9.2-1` |

## Skipped

- `firmware-nvidia-graphics` — unparseable-standin: firmware-nvidia-gsp / firmware-misc-nonfree — nvidia firmware packaging changed
- `firmware-nvidia-tesla-535-gsp` — no-real-standin: none — Tesla GSP firmware is post-bullseye leaf
- `grub-efi-amd64-unsigned` — skip-not-power-useful: grub-efi-amd64=2.04-20 (amd64-only boot; not meaningful on Power)
- `libabsl20240722` — no-real-standin: none — standalone abseil LTS package post-bullseye
- `libdisplay-info2` — no-real-standin: none — libdisplay-info post-bullseye
- `libdnnl3.6` — no-real-standin: none — oneDNN/dnnl not in bullseye as libdnnl
- `libfishcamp1t64` — no-real-standin: none
- `libgprofng0` — no-real-standin: none in bullseye — gprofng arrived with binutils 2.40+
- `libhwasan0` — no-real-standin: none useful on Power — HWASAN is AArch64/x86 sanitizer runtime
- `libigdgmm12` — no-real-standin: none useful on Power — Intel graphics memory manager
- `libimath-3-1-29t64` — no-real-standin: none as Imath — bullseye OpenEXR used IlmBase (libilmbase25)
- `libonnxruntime1.21` — no-real-standin: none in bullseye
- `libplasmaactivities6` — no-real-standin: none Plasma6 — KF5 activities: libkf5activities5=5.78.0-2
- `libqt6bodymovin6` — no-real-standin: none — Qt6 Lottie/Bodymovin; bullseye was Qt5 era
- `librav1e0.7` — no-real-standin: none — rav1e not packaged in bullseye
- `libsbig4t64` — no-real-standin: none
- `libsframe1` — no-real-standin: none in bullseye — SFrame support arrived with binutils 2.40+ (bookworm)
- `libvpl2` — no-real-standin: none useful on Power — Intel oneVPL
- `libxnnpack0.20241108` — no-real-standin: none in bullseye
- `libze1` — no-real-standin: none useful on Power — Intel Level Zero
- `linux-image-6.12.116+deb13-amd64` — skip-not-power-useful: linux-image-5.10.0-*-powerpc/ppc64 family — use Power kernel, not amd64 image
- `qml6-module-qtquick-nativestyle` — no-real-standin: none — Qt6-only module
- `steam-installer` — skip-not-power-useful: steam=1.0.0.68-1 (contrib) — installer split is newer
- `steam-libs` — skip-not-power-useful: steam=1.0.0.68-1
- `steam-libs-i386` — skip-not-power-useful: steam=1.0.0.68-1 (multiarch i386)
- `trelby` — no-real-standin: none in bullseye


## Progress (stand-ins)

- Unique stand-in packages fetched (any arch): **44**
- Deb files in `_pool/active-standins`: see fetch status
- Status: `active-standin-fetch-status.tsv`

### Fetched stand-ins
- `firmware-linux-nonfree`
- `firmware-misc-nonfree`
- `kde-style-breeze`
- `libarmadillo10`
- `libboost-filesystem1.74.0`
- `libboost-iostreams1.74.0`
- `libboost-locale1.74.0`
- `libboost-thread1.74.0`
- `libdcmtk15`
- `libgdal28`
- `libgeos-3.9.0`
- `libgnome-games-support-1-3`
- `libicu67`
- `libjim0.79`
- `libkf5plasma5`
- `libkf5plasmaquick5`
- `libllvm11`
- `libntfs-3g88`
- `libopencolorio1v5`
- `libopenexr25`
- `libopenvdb7.1`
- `liborcus-0.16-0`
- `liborcus-parser-0.16-0`
- `libperl5.32`
- `libplist3`
- `libpoppler-cpp0v5`
- `libpoppler102`
- `libprocps8`
- `libpython3.9`
- `libpython3.9-dev`
- `libpython3.9-minimal`
- `libpython3.9-stdlib`
- `libqmobipocket2`
- `libreiserfscore0`
- `libsoup2.4-1`
- `libspdlog1`
- `libtheora0`
- `libx264-160`
- `libxmlsec1-nss`
- `libzxingcore1`
- `python3.9`
- `python3.9-dev`
- `python3.9-minimal`
- `python3.9-venv`

## Progress (first-seen backports)

- Source list: `active-firstseen-backport-sources.tsv` (**35** unique source versions)
- Source staging: `compile-gaps/02-key-packages/sources/firstseen-backports/`
- Policy: build the **first_seen** binary version for BE; if that is `~exp`/`~rc` and fails, fall back to the first non-experimental upload of the same SONAME and note it.

