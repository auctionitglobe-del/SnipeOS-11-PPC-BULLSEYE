# FINAL-GAP non-exact options (bullseye / bpo / compile)

Source: `FINAL-GAP.tsv` (698 rows) × day-1 Packages + late bpo + current Ports BE.

## Verdict

**Almost none of these names had an exact `~bpo11` package left** — that set was already closed in the next-round backports pass (87/94).

What remains are **non-exact** paths:

| Class | Count | Meaning |
|-------|------:|---------|
| bullseye-provides | 8 | Same capability already in day-1 under another binary (`dbus` Provides the later `dbus-bin` split, etc.) |
| bullseye-related-or-src | 289 | Day-1 had older SONAME / Qt5·KF5 / same source — use those binaries or rebuild that **bullseye** source for BE |
| bpo-related-only | 2 | Not exact name; related bpo binary (`libdcmtk17`, `libqt6core6` without t64) |
| ports-be-only | 306 | Never in bullseye/bpo index; **current Ports already has ppc64/powerpc** — fetch as post-day-1 stand-in |
| be-compile-gap | 6 | Qt6 WebEngine / bodymovin / nativestyle — no BE binary; real compile or drop |
| x86-only | 6 | amd64/EFI/cross — skip on Power |
| skip-intel-only | 1 | `libigdgmm12` |
| no-bullseye-path | 80 | No related day-1, no bpo, no Ports BE hit |

## Practical takeaways

1. **Day-1 parity stand-ins (no new compile):** the 8 Provides + most of the 289 related (especially **t64 → non-t64**, `libavcodec61→58`, `gcr4→gcr`, `kio6→kio`/`kded5`, `gcc-14→gcc-10`). Ship the bullseye-era binary name you already have (or already compiled).
2. **Non-exact backports:** only **2** leftovers with a useful bpo cousin (`libdcmtk19`↔`libdcmtk17~bpo11`, `libqt6core6t64`↔`libqt6core6~bpo11`). Qt6 core for BE is better taken from **Ports** than amd64 bpo.
3. **Could compile / fetch for bullseye userspace (not day-1 exact):** **306** Ports BE packages — binary fetch from current Ports (same pattern as the backports round). Compiling their **sid** source *for* bullseye is possible but is **newer-than-day-1**, not exact parity.
4. **Hard compile gaps:** 6 Qt WebEngine stack packages — Chromium-class; Ports never shipped BE builds.

## Files

- `FINAL-GAP-bullseye-options.tsv` — per-package class + related hits
- `FINAL-GAP.tsv` — original gap list
