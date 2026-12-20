# LE→BE port round status

## Done
- **libqt6core6t64** — fetched Ports BE (ppc64+powerpc)
- **liblerc4** — WE-COMPILED ppc64 (dropped LE-only build-dep)
- **libefivar1t64 / libefiboot1t64** — WE-COMPILED ppc64 (efivar 39-2)
- **libsvtav1enc2** — WE-COMPILED ppc64 (svt-av1 2.3.0+dfsg-1)
- **4× x86-64 cross packages** — skipped (not Power native)

## In flight / next
- pupnp (`libupnp17t64`) — retry with libupnp-doc dropped
- x265 (`libx265-215`) — retry with CMake 4 compat patches
- icu76 / perl5.40 / onednn — sources staged

## Snipe-branded
See `docs/SNIPE-BRANDED-GAP.md` — **17** packages.

FINAL-GAP remaining: **88**
