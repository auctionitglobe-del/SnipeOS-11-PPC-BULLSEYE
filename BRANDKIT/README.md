# SnipeBrandKit

Every branding / look-and-feel asset for the SnipeOS family, collected
per architecture. When a new build "doesn't look right" — menu layout,
wallpaper, boot splash, login screen, installer slides, fastfetch
banner, tray icons — the source of truth is in here.

Layout: `<arch>/<category>/` plus `shared-master/` for the arch-independent
source tree. Same asset can exist per-arch as a file tree **and** packed
inside the `snipeos-branding` deb — the deb is the runtime vehicle, the
files here are the unpacked source-of-truth.

## `shared-master/` — the source everything else is generated from

- `branding/` — master asset tree (copied from
  `F:\Dropbox\SnipeOS\branding`): `Source/` original art (logo shapes,
  slide masters, wordmark, background masters — **PSDs excluded per
  owner decision; they remain at `branding/Source/*.psd` on disk**),
  `wallpaper/`, `icons/`, `logo/`, `plymouth/` (incl. `animation/` +
  `throbber/`), `sddm/snipeos/`, `grub/`, `calamares/`, `lxqt/`,
  `live-overlay/` (full filesystem overlay staged into images).
  `SnipeOS32/scripts/stage-branding.sh` fans this tree out into each
  product's `includes.chroot`.
- `deb-source/snipeos-branding/` — the packaging source that builds
  `snipeos-branding_*.deb` (from `F:\Dropbox\SnipeOS\packages\`): full
  `debian/` (control, rules, install, changelog, copyright, postinst,
  prerm, os-release, lsb-release). Rebuild with `dpkg-buildpackage`;
  bump `debian/changelog` for a new version.
- `deb-source-snipeos11-ppc-be/snipeos-branding/` — same art install
  list, text identity for SnipeOS 11 PPC BE (Debian 11 bullseye,
  `powerpc` / `ppc64`). Rebuild with `BRANDKIT/BUILD-snipeos-branding-ppc.sh`.

## Architectures

| Dir | Product | Base | Status |
|---|---|---|---|
| `i386-SnipeOS32/` | SnipeOS32 (32-bit, trixie) | live-build + squashfs rewraps | current lineage b46 |
| `x86_64-SnipeOS13D/` | SnipeOS 13D (64-bit) | live-build + rewraps | branding deb v0.2.2 |
| `arm64-SnipeBookOS/` | SnipeBookOS (Chromebook kukui/jacuzzi-willow) | docker image build + hooks | branding deb v0.2.0 |
| `ppc64-SnipeOS11-BE/` | SnipeOS 11 PPC BE (64-bit big-endian) | Debian 11 bullseye Ports | branding deb v0.2.2+snipeos11ppc1 |
| `powerpc-SnipeOS11-BE/` | SnipeOS 11 PPC BE (32-bit big-endian) | Debian 11 bullseye Ports | same all.deb as ppc64 |

PPC trees reuse the shared art. Power boot is Open Firmware (`grub-ieee1275`, petitboot, yaboot), not isolinux or `grub-efi-amd64`. See `ppc64-SnipeOS11-BE/boot/POWER-BOOT.md`. Never `ppc64el`.

## What lives where

### `menu/` — LXQt panel & session
- `panel-*.conf` — panel layout: plugin order (`mainmenu, showdesktop,
  desktopswitch, quicklaunch, taskbar, kbindicator, tray,
  statusnotifier, mount, volume, worldclock, quicklaunch2`), iconTheme
  (Papirus), mainmenu icon (`/usr/share/snipeos/icons/snipeos-logo-32.svg`,
  type `fancymenu`), quicklaunch app order.
- `xdg-SnipeOS/` — session-dir configs that override `/etc/xdg/lxqt`
  for the SnipeOS session (panel + pcmanfm-qt settings).
- `snipeos-apply-panel` + autostart desktop (x64) — forces panel.conf
  into the user profile at login; that is *why* panel edits survive
  profile creation.
- `desktop-entries/` (i386) — `snipe-*.desktop` launcher overrides
  (snipeoffice*, davinci-resolve, update).

### `boot/` — BIOS/UEFI boot + splash
- `boot/splash.svg` — master vector for the boot splash (isolinux
  vesamenu). **Known gap:** the rendered `splash.png` is generated at
  live-build time and rewraps never regenerate it — the "Built:" date
  it displays is stale on every rewrap (b45 showed 2026-12-04).
- `boot/isolinux-live/` + `boot/grub-live/` — the actual live-boot
  menu configs + splash.png as shipped (i386, from isotree-b46).
- `boot/plymouth/snipeos-logo/` — Plymouth theme (rose logo + spinner);
  installed-system boot splash. Also a `snipeos-text` variant is
  referenced by hook 9060 (shipped via the branding deb).
- `boot/grub-installed/` — installed-system GRUB assets: backgrounds
  (1024x768 / 3840x2160 / default), `grub-logo.png`, `50_snipeos.cfg`
  (also staged to `/etc/default/grub.d/`).
- `9050-rebrand-bootloader.binary` (x64 hook) — patches binary-side
  bootloader branding at image time.

### `login-sddm/` (i386)
- `theme/` — full SDDM QML theme (Main.qml, theme.conf, backgrounds,
  buttons, preview).
- `sddm.conf.d-snipeos.conf` — points SDDM at the theme.

### `installer-calamares/` (i386)
- `branding/snipeos/` — branding.desc, show.qml, banner/icon/logo,
  welcome + 12 product slides (snipe-browser … steam). Edit these to
  change what the installer shows.

### `fastfetch/` — terminal banner
- i386 `config.jsonc` + `fastfetch-logo.txt` are the **canonical**
  files (system default at `/etc/xdg/fastfetch/config.jsonc`, logo at
  `/usr/share/snipeos/fastfetch-logo.txt`). `{build-id}` renders from
  `BUILD_ID` in os-release — stamped by hook `9075-build33-fixes`
  (i386) / inline in the x64 rewrap script.
- `logo-drafts/` — ASCII iterations v1–v8 + draft.
- x64 port: `rewrap-build38-fastfetch.sh` — injects the same two files
  + BUILD_ID stamp into an unsquashed rootfs.
- **Not a fork:** the fastfetch binary is stock Debian
  (`fastfetch 2.40.4+dfsg-1`); "our" fastfetch is these files only.

### `backgrounds/` (i386)
- `snipeos-default-{1366x768,1920x1080,2560x1440,3840x2160}.jpg`
- `snipeos-lock-{1920x1080,3840x2160}.jpg`

### `icons/` (i386)
- `snipeos-svg/` — master vector logos (16/22/24/32/48/64 +
  lxqt-about-transparent). Panel + apps reference these.
- `hicolor/` — PNG renders at every freedesktop size under both names
  (`snipeos-logo.png`, `distributor-logo.png`) and `places/start-here.png`.
- Loose pixmaps (`snipeos-logo.png`, `snipeoffice.png`).

### `packages/` — the shipped debs
- `snipeos-branding_0.2.0_all.deb` (i386, ARM) / `_0.2.2_all.deb` (x64)
  — **the runtime vehicle**: calamares branding, backgrounds, hicolor
  icons, grub.d cfg, sddm conf, pcmanfm settings in one arch-independent
  package. To rebrand, edit files here then rebuild the deb.
- `snipeos32-desktop_0.1.1_i386.deb` / `snipeos13d-desktop_0.2.5_amd64.deb`
  — metapackages (dependency wiring only).

### `hooks/` — build-time appliers
- i386: `9060-apply-snipeos32-branding` (os-release identity, plymouth
  default/fallback, SDDM, wallpaper, icon fan-out into every hicolor
  size, panel patch), `9065-snipeos-diag` (diag suite install),
  `9075-build33-fixes` (BUILD_ID stamp + misc).
- x64: `9060-apply-snipe-branding`, `9065-snipeos-diag`.
- ARM: `30-branding-user.{jacuzzi-willow,kukui}.sh` — os-release/issue/
  machine-info identity + default user (the two board trees **differ**,
  both kept).

### `diag/` (i386) — the tray/volume-icon tooling
- `tray-icons.sh` — dumps every StatusNotifierItem's IconName/IconPixmap.
- `icon-check.sh` — resolves suspect icon names in the theme and prints
  the **baked glyph colours** — the light-on-light detector.

## The recurring volume-icon bug (fixed per build, keep an eye on it)

Symptom seen on several fresh builds: the volume control in the panel
is invisible. Cause (from `diag/icon-check.sh`): the tray icons used
by `volume`, `statusnotifier` etc. are theme SVGs with **baked
`#dfdfdf` (light-grey) glyphs** — invisible on the light LXQt panel.
The icon files exist; they just render as blank space. Because each
build re-installs the stock icon themes, the bug reappears whenever a
build forgets the override.

- `plugins=... volume ...` in panel.conf is correct — do not "fix" by
  removing the plugin.
- Check with: run `icon-check.sh` on the live system → any
  `audio-volume-*` line reporting `#dfdfdf`/`currentColor` on Papirus
  = the bug is present.
- Fix belongs in the image (icon override or dark-panel pairing), not
  in a user-side tweak.

## Rebuild / reapply procedure (rewrap era)

Rewrap builds never re-run live-build hooks — to change branding on a
shipped image, edit the rootfs (or stage the file) before `mksquashfs`:

1. Edit the asset in this kit / in `includes.chroot` (source of truth
   for the next full build too).
2. Copy the file into the unsquashed rootfs at its in-image path
   (see the mapping above; e.g. config.jsonc -> `/etc/xdg/fastfetch/`).
3. `mksquashfs` -> isotree -> manifest -> xorriso (see
   `docs/EXT4-IMAGE-MIGRATION-PLAYBOOK.md` / rewrap scripts).
4. For a *new* product: install `snipeos-branding_*.deb`, then layer
   the arch-specific hook/applier.

## Known gaps / TODO

- Boot `splash.png` "Built:" date goes stale on every rewrap — needs a
  regenerate step (render from `boot/splash.svg`) or stamp removal.
- x64 tree is sparser than i386 in this kit — the x64 panel/skel
  defaults are applied via `snipeos-apply-panel` + deb payload rather
  than includes; pull more out of `snipeos13d-desktop_0.2.5` if needed.
- ARM ships branding only via the deb + `30-branding-user.sh`; its
  panel.conf lives inside the built image, not in a config tree —
  extract from `snipeos-branding_0.2.0_all.deb` if it must be edited.
