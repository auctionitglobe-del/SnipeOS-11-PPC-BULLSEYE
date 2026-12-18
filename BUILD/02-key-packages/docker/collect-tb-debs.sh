#!/bin/bash
set -euo pipefail
mkdir -p /work/out/ppc64
shopt -s nullglob
n=0
for deb in /chroots/ppc64/build/thunderbird*.deb /chroots/ppc64/build/lightning*.deb; do
  base=$(basename "$deb")
  case "$base" in
    *_ppc64el.deb|*_ppc64le.deb)
      echo "REJECT-LE $base"
      ;;
    *_ppc64.deb|*_all.deb)
      cp -v "$deb" /work/out/ppc64/
      n=$((n+1))
      ;;
    *)
      echo "skip $base"
      ;;
  esac
done
echo "copied $n debs"
ls -lh /work/out/ppc64/thunderbird_78.12.0-1_ppc64.deb /work/out/ppc64/lightning_78.12.0-1_all.deb
ls /work/out/ppc64/thunderbird-l10n-*.deb 2>/dev/null | wc -l
