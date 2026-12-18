#!/bin/bash
# Replace ELFv2 CRYPTOGAMS sha512-p8.s with empty ELFv1 stub (BE ppc64).
set -euo pipefail
f=/build/thunderbird/security/nss/lib/freebl/sha512-p8.s
test -f "$f"
if ! grep -q 'ELFv2 CRYPTOGAMS sha512-p8.s is incompatible' "$f" 2>/dev/null; then
  cp -a "$f" "$f.elfv2-orig"
fi
cat > "$f" <<'EOF'
# Stub: original CRYPTOGAMS sha512-p8.s is ELFv2 (.abiversion 2) and incompatible
# with big-endian ppc64 (ELFv1). USE_PPC_CRYPTO is LE-only in ppc-crypto.h, so
# this symbol is not required on BE — provide an empty ELFv1 object.
.machine	"any"
.abiversion	1
.text
EOF
rm -f /build/thunderbird/obj-thunderbird/security/nss/lib/freebl/freebl_gcm-aes-ppc_c_lib/sha512-p8.o
rm -f /build/thunderbird/obj-thunderbird/security/nss/lib/freebl/freebl_gcm-aes-ppc_c_lib/libgcm-aes-ppc_c_lib.a
rm -f /build/thunderbird/obj-thunderbird/security/nss/lib/freebl/freebl_freeblpriv3/libfreeblpriv3.so
echo "patched $f"
head -8 "$f"
readelf -h /dev/null 2>/dev/null || true
