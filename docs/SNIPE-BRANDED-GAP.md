# Snipe-branded packages — bullseye BE gap

Private SnipeOS names from the Known Source / 13D set. **Not in Debian** (no amd64 day-1, no Ports). BE work is rebuild/rebrand from Snipe packaging, tracked outside Debian FINAL-GAP porting.

**Count:** 17 unique `snipe*` names.

## Inventory

| Package | Version note | In FINAL-GAP? | Role | Suggested BE path |
|---------|--------------|---------------|------|-------------------|
| `snipe-browser` | 140.0.7339.127-1 | yes | Snipe Browser (Chromium-class). Full BE browser port — not Debian. | Major port (Chromium/Qt WebEngine-class). |
| `snipecad` | 0.19.0-1 | not-in-bullseye only | Snipe CAD application. | Build from Snipe source against BE libs; or defer. |
| `snipedeck` | 0.17.0-1 | not-in-bullseye only | Snipe Deck (streamer deck / control surface app). | Build from Snipe source against BE libs; or defer. |
| `snipedesign` | 0.19.0-1 | not-in-bullseye only | Snipe Design (vector/UI design). | Build from Snipe source against BE libs; or defer. |
| `snipefilm` | 0.19.0-1 | not-in-bullseye only | Snipe Film (NLE / video). | Build from Snipe source against BE libs; or defer. |
| `snipefx` | 0.23.1-1 | not-in-bullseye only | Snipe FX (compositing / effects). | Build from Snipe source against BE libs; or defer. |
| `snipegrid` | 0.18.0-1 | not-in-bullseye only | Snipe Grid (layout / grid tools). | Build from Snipe source against BE libs; or defer. |
| `snipehub` | 0.18.0-1 | not-in-bullseye only | Snipe Hub (launcher / content hub). | Build from Snipe source against BE libs; or defer. |
| `snipelight` | 0.20.0-1 | not-in-bullseye only | Snipe Light (lightweight editor / viewer). | Build from Snipe source against BE libs; or defer. |
| `snipeoffice` | 1.0.0 | yes | Snipe Office suite metapackage / rebrand. | Metapackage + LO/OO stack already partly on BE. |
| `snipeos-branding` | 0.2.2+snipeos11ppc1 | shipped | OS branding (logos, os-release, plymouth/theme hooks). Arch:all. Same art as SnipeBrandKit; identity is SnipeOS 11 PPC BE / bullseye. | `BRANDKIT/` + `DEBIANS/all/` |
| `snipeos13d-desktop` | 0.2.5 | yes | SnipeOS 13D desktop metapackage (Depends on Snipe apps + DE). amd64; not a Power binary. | PPC metapackage after Snipe apps exist for BE. |
| `snipepad` | 0.17.0-1 | not-in-bullseye only | Snipe Pad (notes / text). | Build from Snipe source against BE libs; or defer. |
| `snipepdf` | 0.20.0-1 | not-in-bullseye only | Snipe PDF. | Build from Snipe source against BE libs; or defer. |
| `snipephoto` | 0.22.0-1 | not-in-bullseye only | Snipe Photo. | Build from Snipe source against BE libs; or defer. |
| `snipesound` | 0.19.0-1 | not-in-bullseye only | Snipe Sound (audio). | Build from Snipe source against BE libs; or defer. |
| `snipevector` | 0.23.0-1 | not-in-bullseye only | Snipe Vector. | Build from Snipe source against BE libs; or defer. |

## Priority for SnipeOS 11 PPC BE

1. `snipeos-branding` is shipped from the ported SnipeBrandKit. `snipeos13d-desktop` stays open until a PPC metapackage can name real BE deps.
2. App suite (`snipepad`, `snipepdf`, `snipephoto`, …) as Snipe releases them for Power.
3. `snipeoffice` once LO stack deps are green on BE.
4. `snipe-browser` last (Chromium-scale).

## Related Debian gap

Qt WebEngine (`libqt6webengine*`, `qml6-module-qtwebengine`) remains a BE compile wall and blocks a Qt6 WebEngine-based Snipe Browser path.

