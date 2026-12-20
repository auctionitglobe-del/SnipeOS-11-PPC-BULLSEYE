# LE→BE port round (FINAL-GAP ppc64el-only + 1 BE)

## Fetched (Ports BE)
- `libqt6core6t64` 6.11.2+dfsg-10 — ppc64 + powerpc

## Compile queue (Debian source → BE chroot, SnipeOS 11 delivery tree)
Sources under `SOURCE/apps-desktop/le-port-round/` and compile-gaps sources.
Target binaries: liblerc4, libupnp17t64, libefivar1t64/libefiboot1t64, libsvtav1enc2, libx265-215, then icu76 / perl5.40 / onednn.

## Skipped (x86-64 cross toolchains)
- `gcc-14-x86-64-linux-gnu`, `g++-14-x86-64-linux-gnu`, `cpp-14-x86-64-linux-gnu`, `cpp-x86-64-linux-gnu`
  These are cross-compilers *to* x86-64. On Power use native `gcc-14` / `g++-14` instead.

## Snipe-branded
See `docs/SNIPE-BRANDED-GAP.md` (17 packages).
