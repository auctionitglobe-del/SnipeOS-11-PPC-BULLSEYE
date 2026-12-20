# LE→BE port round status

## Done
- **libqt6core6t64** — fetched Ports BE (ppc64+powerpc)
- **liblerc4** — WE-COMPILED ppc64 (dropped LE-only build-dep)
- **libefivar1t64 / libefiboot1t64** — WE-COMPILED ppc64 (efivar 39-2)
- **4× x86-64 cross packages** — skipped (not Power native)

## In flight / next
- pupnp (`libupnp17t64`) — archive built; packaging failed on docs (fix ready)
- svt-av1 / x265 — compiling under QEMU (LTO slow)
- icu76 / perl5.40 / onednn — sources staged

## Snipe-branded
See `docs/SNIPE-BRANDED-GAP.md` — **17** packages.

FINAL-GAP remaining: **89**
