#!/bin/bash
# rewrap-build38-fastfetch.sh
# build38 = build37 content + fastfetch feature ported from SnipeOS32:
#   - /etc/xdg/fastfetch/config.jsonc  (system default; comment edition-adjusted)
#   - /usr/share/snipeos/fastfetch-logo.txt (verbatim from SnipeOS32 includes)
#   - BUILD_ID stamp in /usr/lib/os-release (same role as 32-bit hook 9075 step 3;
#     without it the config's "{pretty-name} - built {build-id}" renders empty)
# Pipeline: edit unsquashed rootfs -> mksquashfs -> selective hardlink tree copy
# (zero deletions) -> xorriso mkisofs-mode assembly with proper boot-info-table
# patching (the lesson of broken build37: never use boot_image keep).
# Output written INSIDE the docker volume, never to the host, pending the
# user's designated Dropbox output path.
set -e
shopt -s dotglob

echo "==> quarantine CR-stray artifacts from the failed first attempt"
# The first pipeline run executed this same script while it had CRLF line
# endings: every path gained a trailing carriage return and stray directories
# named 'fastfetch\r' / 'snipeos\r' were created inside the rootfs. They are
# MOVED aside into quarantine (never deleted) so the image is clean.
mkdir -p /work/quarantine-cr-strays
for stray in "/work/rootfs/etc/xdg/fastfetch"$'\r' "/work/rootfs/usr/share/snipeos"$'\r'; do
    if [ -e "$stray" ]; then
        mv "$stray" /work/quarantine-cr-strays/
        echo "    quarantined: $stray"
    fi
done

echo "==> install fastfetch feature into rootfs"
mkdir -p /work/rootfs/etc/xdg/fastfetch
cp /ff-in/config.jsonc /work/rootfs/etc/xdg/fastfetch/config.jsonc
# edition-adjust the header comment only (content verbatim otherwise)
sed -i '1s|.*|// SnipeOS fastfetch system default (ported from SnipeOS32 build33)|' /work/rootfs/etc/xdg/fastfetch/config.jsonc
mkdir -p /work/rootfs/usr/share/snipeos
cp /ff-in/fastfetch-logo.txt /work/rootfs/usr/share/snipeos/fastfetch-logo.txt

echo "==> stamp BUILD_ID (UTC build date, per 32-bit hook 9075)"
OSREL=/work/rootfs/usr/lib/os-release
STAMP="$(date -u +'%Y-%m-%d %H:%M UTC')"
if grep -q '^BUILD_ID=' "$OSREL" 2>/dev/null; then
    sed -i "s|^BUILD_ID=.*|BUILD_ID=\"${STAMP}\"|" "$OSREL"
else
    echo "BUILD_ID=\"${STAMP}\"" >> "$OSREL"
fi
echo "    BUILD_ID: ${STAMP}"

echo "==> verify feature files"
ls -la /work/rootfs/etc/xdg/fastfetch/config.jsonc /work/rootfs/usr/share/snipeos/fastfetch-logo.txt
head -3 /work/rootfs/etc/xdg/fastfetch/config.jsonc

echo "==> repack squashfs as filesystem.squashfs.b38 (long step)"
mksquashfs /work/rootfs /work/filesystem.squashfs.b38 -comp xz -noappend -no-progress 2>&1 | tail -3

echo "==> stage isotree-b38 (hardlink copy, zero deletions)"
mkdir -p /work/isotree-b38/live
for item in /work/isotree/*; do
    [ "$(basename "$item")" = live ] || cp -al "$item" /work/isotree-b38/
done
for item in /work/isotree/live/*; do
    [ "$(basename "$item")" = filesystem.squashfs ] || cp -al "$item" /work/isotree-b38/live/
done
cp /work/filesystem.squashfs.b38 /work/isotree-b38/live/filesystem.squashfs

echo "==> build ISO (iso-level 3, boot info table patched, output in volume)"
xorriso -as mkisofs \
  -o /work/snipeos-13d-build38.iso \
  -iso-level 3 \
  -V "SnipeOS-13d-B38" \
  -isohybrid-mbr --interval:local_fs:0s-15s:zero_mbrpt,zero_gpt,zero_apm:/iso-in/snipeos-13d-build36.iso \
  -partition_cyl_align off \
  -partition_offset 16 \
  --mbr-force-bootable \
  -apm-block-size 2048 \
  -iso_mbr_part_type 0x00 \
  -c /isolinux/boot.cat \
  -b /isolinux/isolinux.bin \
  -no-emul-boot \
  -boot-load-size 4 \
  -boot-info-table \
  -eltorito-alt-boot \
  -e /boot/grub/efi.img \
  -no-emul-boot \
  -boot-load-size 6656 \
  -isohybrid-gpt-basdat \
  -isohybrid-apm-hfsplus \
  -r -J -l \
  /work/isotree-b38 2>&1 | tail -4

echo "==> verify boot structure"
xorriso -indev /work/snipeos-13d-build38.iso -report_el_torito plain 2>/dev/null | head -12
ls -la /work/snipeos-13d-build38.iso
echo "==> BUILD38-PIPELINE-DONE"
