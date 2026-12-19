# Final gap list (after backports BE round)

## Closed this round
- Fetched into `SnipeOS-PPC-BE-Bullseye/DEBIANS/` from current Debian Ports BE (`ppc64`/`powerpc`) and/or bullseye-backports `Architecture: all`
- Count closed from next-round list: **87** packages

## Still open from next-round (backports)
| Package | Status | Notes |
|---|---|---|
| `libigdgmm12` | skip-intel-only | no Power GPU need |
| `libqt6bodymovin6` | be-compile-gap | no BE binary on current Ports sid |
| `libqt6webenginecore6` | be-compile-gap | no BE binary on current Ports sid |
| `libqt6webenginecore6-bin` | be-compile-gap | no BE binary on current Ports sid |
| `libqt6webenginequick6` | be-compile-gap | no BE binary on current Ports sid |
| `qml6-module-qtquick-nativestyle` | be-compile-gap | no BE binary on current Ports sid |
| `qml6-module-qtwebengine` | be-compile-gap | no BE binary on current Ports sid |

## Full remaining gap (excl. Snipe Create apps)
See [`FINAL-GAP.tsv`](FINAL-GAP.tsv) — **698** packages that were never in bullseye day-1 / not closed by this BE fetch.

Snipe Create replacements are tracked in [`craft-to-snipe.tsv`](craft-to-snipe.tsv) and are not treated as Debian gaps.
