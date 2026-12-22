#!/bin/bash
set -euo pipefail

PRODUCT_NAME="${PRODUCT_NAME:-SnipeOS for Chromebook}"
PRODUCT_VERSION="${PRODUCT_VERSION:-0.7.0}"
DEFAULT_USER="${DEFAULT_USER:-snipe}"
DEFAULT_PASSWORD="${DEFAULT_PASSWORD:-snipe}"

echo "==> product identity (SnipeOS 13D for Chromebook)"
# Prefer helper when present in image tools; else inline
if [[ -x /usr/local/bin/snipe-apply-product-name ]]; then
  /usr/local/bin/snipe-apply-product-name / "${PRODUCT_VERSION}"
else
  cat >/etc/os-release <<EOF
PRETTY_NAME="${PRODUCT_NAME} ${PRODUCT_VERSION}"
NAME="${PRODUCT_NAME}"
VERSION_ID="${PRODUCT_VERSION}"
VERSION="${PRODUCT_VERSION} (fennel14 / kukui)"
VARIANT="SnipeOS 13D for Chromebook"
VARIANT_ID=chromebook-kukui
ID=snipebookos
ID_LIKE=debian
HOME_URL="https://snipebrowser.com/os/"
SUPPORT_URL="https://snipebrowser.com/os/"
BUG_REPORT_URL="https://snipebrowser.com/os/"
EOF
  echo "${PRODUCT_NAME} ${PRODUCT_VERSION} \\n \\l" >/etc/issue
  echo "${PRODUCT_NAME} ${PRODUCT_VERSION}" >/etc/issue.net
  printf 'PRETTY_HOSTNAME=%s\n' "${PRODUCT_NAME}" >/etc/machine-info
  cat >/etc/lsb-release <<EOF
DISTRIB_ID=SnipeOS
DISTRIB_RELEASE=${PRODUCT_VERSION}
DISTRIB_CODENAME=kukui
DISTRIB_DESCRIPTION="SnipeOS 13D for Chromebook"
EOF
fi

echo "==> default user ${DEFAULT_USER}"
if ! id -u "$DEFAULT_USER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash -G sudo,audio,video,plugdev,netdev "$DEFAULT_USER"
fi
echo "${DEFAULT_USER}:${DEFAULT_PASSWORD}" | chpasswd
# Do NOT expire the password — LightDM "change password" with no old-password
# prompt is confusing and blocks autologin.
chage -m 0 -M 99999 -d "$(date +%F)" "$DEFAULT_USER" 2>/dev/null || chage -d -1 "$DEFAULT_USER" 2>/dev/null || true

mkdir -p /etc/sudoers.d
echo "${DEFAULT_USER} ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/90-snipe-firstboot
chmod 440 /etc/sudoers.d/90-snipe-firstboot

# Light hint for 3 GiB machines
mkdir -p /etc/snipebookos
cat >/etc/snipebookos/README <<'EOF'
SnipeOS for Chromebook (kukui / fennel14)
- Product name: SnipeOS for Chromebook (tree/channel may still say snipebookos)
- Wi-Fi: NetworkManager; if firmware missing, check dmesg | grep -i firmware
- GPU: Panfrost (Mali-G72). If glitches, try locking GPU freq (velvet kukui notes)
EOF

systemctl enable NetworkManager || true
# Graphical greeter is opt-in until dual-DRM Xorg is proven (see 35-xorg-mediatek.sh).
systemctl set-default multi-user.target || true
