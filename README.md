# SnipeOS 11 PPC Bullseye

Full **architectural parity** tree for SnipeOS on **big-endian PowerPC**, matched to **Debian 11 (bullseye)** day-1 package versions.

This repository preserves what we already fetched and rebuilt so it cannot disappear from Ports mirrors mid-hunt. The `_index/lookup-*.tsv` files in the parent project list the **entire** bullseye/Ports archive (tens of thousands of packages). **This repo is the SnipeOS wanted/matched subset**, not a mirror of all of Debian.

## Links

- [SnipeBrowser](https://snipebrowser.com/)
- [SnipeSearch forum](https://snipesearch.proboards.com/)
- [Discord](https://discord.com/invite/vs3eh5YhX)

| | |
|---|---|
| **Debian** | **11** (codename **bullseye**; snapshot era ~2021-08-15 / 11.0) |
| **Architectures** | `ppc64` (64-bit BE), `powerpc` (32-bit BE), `all` |
| **Excluded** | `ppc64el` (little-endian) — never used |
| **Wanted list** | [`wanted-bullseye-exact.tsv`](wanted-bullseye-exact.tsv) — 208 packages |

```
SnipeOS-PPC-BE-Bullseye/
├── README.md
├── wanted-bullseye-exact.tsv
├── PACKAGES.tsv
├── SOURCE-MANIFEST.tsv
├── SHA256SUMS
├── SOURCE/                 # Debian sources we downloaded (6 hunt categories)
│   ├── apps-desktop/
│   ├── firmware/
│   ├── graphics-stack/
│   ├── kernel-boot/
│   ├── key-packages/
│   ├── lxqt-stack/
│   ├── network-stack/
│   └── not-deliverable/    # sourced; will not build usable BE bins
├── DEBIANS/                # matched binary tree
│   ├── ppc64/<category>/
│   ├── powerpc/<category>/
│   └── all/<category>/
├── BUILD/                  # reproduce WE-COMPILED packages
│   ├── 01-graphics-stack/
│   ├── 02-key-packages/
│   └── deps/
└── BRANDKIT/               # SnipeBrandKit + ppc64/powerpc SnipeOS 11 trees
```

Branding: [`BRANDKIT/`](BRANDKIT/README.md). Same art as the other SnipeOS products; `snipeos-branding` identity strings are SnipeOS 11 PPC BE / bullseye. Rebuild with `BRANDKIT/BUILD-snipeos-branding-ppc.sh`.

---

## Six categories

Aligned with the SnipeOS bullseye hunt inventories:

| Category | Role |
|---|---|
| `apps-desktop` | Desktop applications (gimp, firefox-esr, games, …) |
| `firmware` | `firmware-*` blobs |
| `graphics-stack` | Xorg, Mesa, libdrm, drivers |
| `kernel-boot` | Kernels, grub/ieee1275, initramfs, shim-related |
| `key-packages` | Core apps and parity rebuilds (bash, thunderbird, kodi, …) |
| `lxqt-stack` | LXQt desktop |
| `network-stack` | NetworkManager, wpa, modemmanager, … |

`SOURCE/` uses those six folders. Categories without local `.dsc`/orig tarballs yet still have a placeholder README; their **binaries** (when found on Ports) are under `DEBIANS/`. `not-deliverable/` holds sources we fetched but could not turn into usable BE packages (shim*, mokutil, wine).

---

## Coverage (wanted list)

Against `wanted-bullseye-exact.tsv` (208 packages):

| Status | Count |
|---|---:|
| Exact-name BE `.deb` present | **197** |
| Stand-in (different BE name) | **3** (`grub-efi-*` → ieee1275; `linux-image-amd64` → powerpc*) |
| Sourced, not deliverable on BE | **6** (shim*, mokutil, wine32/64) |
| Never available / not queued | **2** (`guvcview`, `nautilus-dropbox`) |

Binary inventory: **412** `.deb` files under `DEBIANS/` (wanted hits + WE-COMPILED companions).

See [`PACKAGES.tsv`](PACKAGES.tsv) (`origin` = `found` \| `we-compiled` \| `stand-in` \| `MISSING` \| `STAND-IN`).

The parent-project lookups (`lookup-all-bullseye.tsv` ~29k rows, `lookup-powerpc.tsv` / `lookup-ppc64.tsv` ~76k each) are the **full archive indexes** used to hunt. More packages can still be pulled from those indexes into this tree in a later pass.

---

## SOURCE (downloaded)

### `graphics-stack`

| Source | Version |
|---|---|
| `libdrm` | 2.4.104-1 |
| `xf86-input-wacom` | 0.34.99.1-1 |
| `xserver-xorg-video-intel` | 2.99.917+git20200714-1 |
| `xserver-xorg-video-vmware` | 13.3.0-3 |

### `key-packages`

| Source | Version |
|---|---|
| `bash` | 5.1-2 |
| `coreutils` | 8.32-4 |
| `darktable` | 3.4.1-5 |
| `zenity` | 3.32.0-6 |
| `ayatana-ido` | 0.8.2-1 |
| `kodi` | 19.1+dfsg2-2 |
| `thunderbird` | 78.12.0-1 |

### `lxqt-stack`

| Source | Version |
|---|---|
| `lxqt-qtplugin` | 0.16.0-1 |
| `libfm-qt` | 0.16.0-3 |

### `not-deliverable`

| Source | Version | Blocker |
|---|---|---|
| `mokutil` | 0.3.0+1538710437.fb6250f-1 | no `libefivar-dev` on BE |
| `shim` | 15.4-7 | no gnu-efi / sbsigntool / pesign |
| `shim-helpers-amd64-signed` | 1+15.4+7 | amd64 EFI blob |
| `wine` | 5.0.3-3 | `PCONTEXT` / `winnt.h` |

Found-on-Ports packages without local source tarballs can be re-fetched from:

```text
https://snapshot.debian.org/archive/debian/20210815T000000Z/
```

---

## DEBIANS

`DEBIANS/<arch>/<category>/<package>_<version>_<arch>.deb`

- **`found`** — exact bullseye version already on BE Ports  
- **`we-compiled`** — rebuilt from `SOURCE/` with `BUILD/`  
- **`stand-in`** — BE-native package for an amd64-only wanted name  

---

## BUILD

```
BUILD/
├── 01-graphics-stack/   # docker + Arch-widen patches
├── 02-key-packages/     # build-generic.sh, QUEUE.tsv, TB/kodi helpers
└── deps/                # staged build-dependency .debs
```

Rebuild in a bullseye BE chroot / QEMU user-mode (**never ppc64el**). Point sources at `SOURCE/<category>/…` and apply `BUILD/*/patches` or the inline patches in `build-generic.sh`.

---

## WE-COMPILED summary

| Package | Version | Arch |
|---|---|---|
| bash (+ builtins/static/doc) | 5.1-2 | ppc64 |
| coreutils | 8.32-4 | ppc64 |
| darktable | 3.4.1-5 | ppc64 |
| zenity (+ common) | 3.32.0-6 | ppc64 |
| libayatana-ido3-* | 0.8.2-1 | ppc64 |
| lxqt-qtplugin | 0.16.0-1 | ppc64 |
| libfm-qt* | 0.16.0-3 | ppc64 |
| kodi (+ splits) | 19.1+dfsg2-2 | ppc64 |
| thunderbird (+ lightning/l10n) | 78.12.0-1 | ppc64 |
| libdrm* (incl. intel1) | 2.4.104-1 | ppc64 + powerpc |
| xserver-xorg-input-wacom | 0.34.99.1-1 | ppc64 + powerpc |
| xserver-xorg-video-intel | 2.99.917+git20200714-1 | ppc64 |
| xserver-xorg-video-vmware | 13.3.0-3 | ppc64 |

---

## Large files (Git LFS)

Files over GitHub’s 100 MB blob limit are tracked with **Git LFS**:

- `SOURCE/key-packages/thunderbird/thunderbird_78.12.0.orig.tar.xz`
- `DEBIANS/all/key-packages/supertux-data_0.6.2-1_all.deb`

```bash
git lfs install
git lfs pull
```

---

## Verify

```bash
sha256sum -c SHA256SUMS
```

---

## License

Debian packages retain their upstream and Debian packaging licenses. See each source under `SOURCE/`.
