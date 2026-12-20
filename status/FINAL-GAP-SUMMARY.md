# FINAL-GAP (after related / earliest round)

## This round
- **Bullseye alternatives (day-1 BE):** 703 unique debs fetched (`related-round-alts-fetch-status.tsv`)
- **Earliest correct-name BE:** 292 packages (`related-round-earliest-fetch-status.tsv`)
- Closed from gap (alt and/or earliest): **295**
- Remaining gap: **97**

## Remaining by reason
- `never-in-bullseye-or-bpo`: 90
- `be-compile-gap`: 6
- `skip-intel-only`: 1

## Earliest-BE misses
- `g++-x86-64-linux-gnu`: no-earliest-be (no-be-in-snapshot)
- `gcc-x86-64-linux-gnu`: no-earliest-be (no-be-in-snapshot)
- `libefiboot1t64`: no-earliest-be (no-be-in-snapshot)
- `libefivar1t64`: no-earliest-be (no-be-in-snapshot)
- `libsphinxbase3t64`: no-earliest-be (no-be-in-snapshot)

Note: intentional doubleups — bullseye-era SONAME/Qt5/KF5 alts **and** earliest BE build of the newer package name.
