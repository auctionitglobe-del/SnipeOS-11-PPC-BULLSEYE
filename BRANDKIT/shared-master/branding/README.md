# Branding sources

Drop finished SnipeOS artwork here. Packaging copies staged/assembled trees into `packages/snipeos-branding/` via `debian/install`.

**Full size / format checklist:** [`docs/branding-assets.md`](../docs/branding-assets.md).

## Status — v1 assets complete

| Surface | Master / source | Staged / assembled | In packaging install |
|---------|-----------------|--------------------|----------------------|
| Logomark / wordmark | `Source/snipe-logomark.png`, `snipeos-wordmark.png` | `logo/` ladders | via icons / themes |
| Wallpaper + lock | `Source/Backgrounds/bjarstin-rose-*.jpg` | `wallpaper/` | ✅ `/usr/share/backgrounds/snipeos/` |
| Avatar | `Source/avatar-default.png` (crop from yayangart) | `sddm/avatar*.png` | ✅ SDDM `user.png` |
| Plymouth | staged assets + spinner | `plymouth/snipeos-logo/` | ✅ |
| SDDM | wallpaper + wordmark + avatar | `sddm/snipeos/` | ✅ |
| Calamares | `Source/welcome.jpg` + `Source/slides/` | `calamares/snipeos/` (12 slides) | ✅ |
| GRUB | `Source/grub.jpg` | `grub/` | ✅ |
| Icons | from logomark | `icons/` ladders | ✅ hicolor + pixmaps |
| LXQt wallpaper | — | `lxqt/pcmanfm-qt-lxqt-settings.conf` | ✅ |

**Not required for first ISO:** mono/stacked logos, brand palette doc, extra slideshow apps, custom cursor.

## Format policy: PNG masters only

**Hard rules:**
1. **Masters are PNG** for logos/icons (wallpapers/slides/GRUB may be JPG).
2. **Never make a PNG from an SVG.** Resize PNG masters only.
3. **SVG is last-resort only** when an OS path literally demands `.svg`.

## Regenerating (Windows-friendly — Node)

```text
cd .svgtools && npm install   # once (sharp)

node export-pngs.mjs              # logo ladders
node export-wallpapers.mjs        # wallpaper / lock JPG sizes
node stage-branding.mjs           # calamares art, plymouth assets, sddm art, icons, grub
node gen-win10-spinner.mjs        # optional: regenerate throbber frames
node assemble-plymouth-theme.mjs
node assemble-sddm-theme.mjs
node assemble-calamares-slides.mjs
node crop-avatar.mjs              # optional: re-crop avatar-default.png
```

## Folders

```text
branding/
├── Source/         # PNG/JPG masters (+ optional SVG side file)
├── logo/           # PNG size ladders
├── wallpaper/      # desktop + lock
├── plymouth/       # assets + assembled `snipeos-logo/`
├── sddm/           # art + assembled `snipeos/` + snipeos.conf
├── calamares/      # product art + slideshow/ + assembled `snipeos/`
├── lxqt/           # default wallpaper settings for pcmanfm-qt
├── icons/          # distributor / start-here / snipeos-logo ladders
└── grub/           # backgrounds + 50_snipeos.cfg
```
