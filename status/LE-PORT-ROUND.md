# LE→BE port round status

## Done
- **libqt6core6t64** — fetched Ports BE (ppc64+powerpc)
- **liblerc4** — WE-COMPILED ppc64
- **libefivar1t64 / libefiboot1t64** — WE-COMPILED ppc64 (efivar 39-2)
- **libsvtav1enc2** — WE-COMPILED ppc64 (svt-av1 2.3.0+dfsg-1)
- **libx265-215** — WE-COMPILED ppc64 (x265 4.1-2; CMake 4 compat)
- **4× x86-64 cross packages** — skipped (not Power native)

## In flight / next
- pupnp (`libupnp17t64`) — retry (drop libupnp-doc; prior fail was bad `-N` on dpkg-buildpackage)
- icu76 / perl5.40 / onednn — sources staged

## Snipe-branded
See `docs/SNIPE-BRANDED-GAP.md` — **17** packages.

FINAL-GAP remaining: **87**
