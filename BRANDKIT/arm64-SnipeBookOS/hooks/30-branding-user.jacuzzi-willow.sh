#!/bin/bash
set -euo pipefail

PRODUCT_NAME="${PRODUCT_NAME:-SnipeOS for Chromebook}"
PRODUCT_VERSION="${PRODUCT_VERSION:-0.1.0}"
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
VERSION="${PRODUCT_VERSION} (willow / jacuzzi)"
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
SnipeOS for Chromebook (jacuzzi / willow)
- Product name: SnipeOS for Chromebook (tree/channel may still say snipebookos)
- Wi-Fi: NetworkManager; if firmware missing, check dmesg | grep -i firmware
- GPU: Panfrost (Mali-G72). If glitches, try locking GPU freq (velvet kukui notes)
EOF

systemctl enable NetworkManager || true
# GUI is default from 0.1.3 (panel-1drm proven on Willow). Hook 35 enables LightDM.

# SnipeOffice ships templated .desktop files under /opt/.../share/xdg with unsubstituted
# ${PRODUCTNAME}/${UNIXBASISROOTNAME} — those show as literal trash in the Office menu.
# Emit clean SnipeOffice launchers with per-app Papirus/LibreOffice icons (not the suite wordmark).
if [[ -x /opt/SnipeOffice/program/soffice ]]; then
  echo "==> write clean SnipeOffice menu entries (per-app icons)"
  mkdir -p /usr/share/applications
  SO=/opt/SnipeOffice/program/soffice
  write_so() {
    local dest="$1" name="$2" gen="$3" args="$4" cats="$5" icon="$6"
    cat >"/usr/share/applications/${dest}" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=${name}
GenericName=${gen}
Comment=${name}
TryExec=${SO}
Exec=${SO} ${args}
Icon=${icon}
Categories=${cats}
Terminal=false
StartupNotify=true
EOF
  }
  write_so snipeoffice.desktop "SnipeOffice" "Office Suite" "" "Office;" libreoffice-main
  write_so snipeoffice-writer.desktop "SnipeOffice Writer" "Word Processor" "--writer %U" "Office;WordProcessor;" libreoffice-writer
  write_so snipeoffice-calc.desktop "SnipeOffice Calc" "Spreadsheet" "--calc %U" "Office;Spreadsheet;" libreoffice-calc
  write_so snipeoffice-impress.desktop "SnipeOffice Impress" "Presentation" "--impress %U" "Office;Presentation;" libreoffice-impress
  write_so snipeoffice-draw.desktop "SnipeOffice Draw" "Drawing" "--draw %U" "Office;Graphics;" libreoffice-draw
  write_so snipeoffice-math.desktop "SnipeOffice Math" "Formula Editor" "--math %U" "Office;Education;" libreoffice-math
  write_so snipeoffice-base.desktop "SnipeOffice Base" "Database" "--base %U" "Office;Database;" libreoffice-base
  # Drop any leftover templated copies that still expand to \${PRODUCTNAME}
  for junk in /usr/share/applications/snipeoffice-xsltfilter.desktop \
              /usr/share/applications/snipeoffice-startcenter.desktop; do
    rm -f "$junk" 2>/dev/null || true
  done
fi

# LightDM still shows stock Debian wallpaper unless greeter background is set.
WALL1366=/usr/share/backgrounds/snipeos/snipeos-default-1366x768.jpg
WALL1080=/usr/share/backgrounds/snipeos/snipeos-default-1920x1080.jpg
WALL="$WALL1366"
[[ -f "$WALL1080" ]] && WALL="$WALL1080"
if [[ -f "$WALL" ]]; then
  echo "==> LightDM greeter wallpaper → $WALL"
  mkdir -p /etc/lightdm/lightdm-gtk-greeter.conf.d
  cat >/etc/lightdm/lightdm-gtk-greeter.conf.d/50-snipeos.conf <<EOF
[greeter]
background=${WALL}
theme-name=Adwaita-dark
icon-theme-name=Papirus-Dark
EOF
fi

# Default LXQt wallpaper for new users / skel.
if [[ -f "$WALL1366" ]]; then
  mkdir -p /etc/skel/.config/pcmanfm-qt/lxqt
  cat >/etc/skel/.config/pcmanfm-qt/lxqt/settings.conf <<EOF
[Desktop]
Wallpaper=${WALL1366}
WallpaperMode=stretch
FgColor=#ffffff
BgColor=#2a2a2a
ShadowColor=#000000
EOF
  if id -u "$DEFAULT_USER" >/dev/null 2>&1; then
    home=$(getent passwd "$DEFAULT_USER" | cut -d: -f6)
    mkdir -p "$home/.config/pcmanfm-qt/lxqt"
    cp -f /etc/skel/.config/pcmanfm-qt/lxqt/settings.conf "$home/.config/pcmanfm-qt/lxqt/"
    chown -R "$DEFAULT_USER:$DEFAULT_USER" "$home/.config/pcmanfm-qt" 2>/dev/null || true
  fi
fi

# Panel volume/power icons are Papirus *symbolic* SVGs with baked #dfdfdf.
# Papirus and Papirus-Dark ship the SAME panel audio-volume-*.svg — swapping
# icon themes cannot fix light-on-light. Colorize from the light Qt palette
# (Windows style) so ColorScheme-Text becomes dark on the light panel.
# Greeter stays Papirus-Dark (dark background).
mkdir -p /etc/xdg/lxqt
cat >/etc/xdg/lxqt/lxqt.conf <<'EOF'
[General]
icon_theme=Papirus
icon_follow_color_scheme=true
theme=light

[Qt]
style=Windows
EOF

# Light theme VolumePopup barely styles the slider → white groove on white popup.
# Append contrast rules (idempotent).
LIGHT_QSS=/usr/share/lxqt/themes/light/lxqt-panel.qss
if [[ -f "$LIGHT_QSS" ]] && ! grep -q 'SnipeOS volume contrast' "$LIGHT_QSS"; then
  echo "==> patch light lxqt-panel.qss volume/slider contrast"
  cat >>"$LIGHT_QSS" <<'EOF'

/* SnipeOS volume contrast — symbolic tray icons need palette colorize; slider needs explicit colors */
VolumePopup {
  color: #202020;
  background: #f0f0f0;
}
VolumePopup QLabel {
  color: #202020;
}
VolumePopup QSlider::groove:vertical {
  background: #8a8a8a;
  width: 8px;
  border-radius: 3px;
}
VolumePopup QSlider::handle:vertical {
  background: #303030;
  border: 1px solid #101010;
  height: 16px;
  margin: 0 -5px;
  border-radius: 4px;
}
VolumePopup QSlider::add-page:vertical {
  background: #cfcfcf;
  border-radius: 3px;
}
VolumePopup QSlider::sub-page:vertical {
  background: #4a90d9;
  border-radius: 3px;
}
VolumePopup QPushButton {
  color: #202020;
}
EOF
fi

# Branding panel.conf often ships iconTheme=Papirus-Dark — force light-tray icons.
if [[ -f /etc/xdg/lxqt/panel.conf ]]; then
  echo "==> LXQt panel iconTheme → Papirus (light tray contrast)"
  sed -i 's/^iconTheme=.*/iconTheme=Papirus/' /etc/xdg/lxqt/panel.conf || true
  if ! grep -q '^iconTheme=' /etc/xdg/lxqt/panel.conf; then
    sed -i '1a iconTheme=Papirus' /etc/xdg/lxqt/panel.conf || true
  fi
fi

# Seed lxqt.conf early; panel.conf is re-copied after quicklaunch edits below.
mkdir -p /etc/skel/.config/lxqt
cp -f /etc/xdg/lxqt/lxqt.conf /etc/skel/.config/lxqt/lxqt.conf
if id -u "$DEFAULT_USER" >/dev/null 2>&1; then
  home=$(getent passwd "$DEFAULT_USER" | cut -d: -f6)
  mkdir -p "$home/.config/lxqt"
  cp -f /etc/xdg/lxqt/lxqt.conf "$home/.config/lxqt/lxqt.conf"
  chown -R "$DEFAULT_USER:$DEFAULT_USER" "$home/.config/lxqt" 2>/dev/null || true
fi

# Start button: branding panel.conf points at Debian swirl — use Snipe logo file.
SNIPE_LOGO=""
for cand in \
  /usr/share/icons/hicolor/48x48/apps/snipeos-logo.png/snipeos-logo-48.png \
  /usr/share/icons/hicolor/64x64/apps/snipeos-logo.png/snipeos-logo-64.png \
  /usr/share/pixmaps/snipeos-logo.png/snipeos-logo-256.png \
  /usr/share/pixmaps/snipeos-logo.png
do
  [[ -f "$cand" ]] && { SNIPE_LOGO=$cand; break; }
done
if [[ -n "$SNIPE_LOGO" && -f /etc/xdg/lxqt/panel.conf ]]; then
  echo "==> LXQt mainmenu icon → $SNIPE_LOGO"
  sed -i "s|^icon=.*mainmenu.*|icon=${SNIPE_LOGO}|" /etc/xdg/lxqt/panel.conf || true
  # Also force if key exists under [mainmenu]
  if grep -q '^\[mainmenu\]' /etc/xdg/lxqt/panel.conf; then
    awk -v logo="$SNIPE_LOGO" '
      BEGIN{inmm=0}
      /^\[mainmenu\]/{inmm=1; print; next}
      /^\[/{inmm=0}
      inmm && /^icon=/{print "icon=" logo; next}
      {print}
    ' /etc/xdg/lxqt/panel.conf >/etc/xdg/lxqt/panel.conf.new \
      && mv /etc/xdg/lxqt/panel.conf.new /etc/xdg/lxqt/panel.conf
  fi
fi

# Snipe Browser: icon was missing (cog fallback) and first-run hits thorium.rocks/welcome.
# Branding ships logos as nested dirs (…/snipeos-logo.png/snipeos-logo-48.png) — symlink flat names.
echo "==> Snipe Browser icon + newtab policies"
for sz in 16 22 24 32 48 64 128 256 512; do
  src="/usr/share/icons/hicolor/${sz}x${sz}/apps/snipeos-logo.png/snipeos-logo-${sz}.png"
  if [[ -f "$src" ]]; then
    ln -sfn "snipeos-logo.png/snipeos-logo-${sz}.png" \
      "/usr/share/icons/hicolor/${sz}x${sz}/apps/snipe.png"
    ln -sfn "snipeos-logo.png/snipeos-logo-${sz}.png" \
      "/usr/share/icons/hicolor/${sz}x${sz}/apps/snipe-browser.png"
  fi
done
SNIPE_ICON_FILE=""
for cand in \
  /usr/share/icons/hicolor/48x48/apps/snipeos-logo.png/snipeos-logo-48.png \
  /usr/share/pixmaps/snipeos-logo.png/snipeos-logo-256.png \
  /usr/share/pixmaps/snipeos-logo.png
do
  [[ -f "$cand" ]] && { SNIPE_ICON_FILE=$cand; break; }
done
BROWSER_ICON=snipe
[[ -n "$SNIPE_ICON_FILE" ]] && BROWSER_ICON=$SNIPE_ICON_FILE
cat >/usr/share/applications/snipe.desktop <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Snipe Browser
GenericName=Web Browser
Comment=Snipe Browser
TryExec=/usr/bin/snipe
Exec=/usr/bin/snipe %U
Icon=${BROWSER_ICON}
Terminal=false
Categories=Network;WebBrowser;
MimeType=text/html;text/xml;application/xhtml+xml;application/pdf;x-scheme-handler/http;x-scheme-handler/https;
StartupNotify=true
StartupWMClass=snipe
EOF

# Kill thorium.rocks/welcome on first run. Homepage policies alone do NOT override
# Thorium's baked-in first_run_tabs — need initial_preferences + --no-first-run + sentinel.
echo "==> Snipe Browser: newtab (not thorium.rocks/welcome)"
for pdir in \
  /etc/chromium/policies/managed \
  /etc/thorium/policies/managed \
  /etc/snipe/policies/managed \
  /etc/snipe-browser/policies/managed \
  /etc/opt/chrome/policies/managed \
  /opt/snipebrowser/policies/managed
do
  mkdir -p "$pdir"
  cat >"$pdir/snipe-newtab.json" <<'EOF'
{
  "HomepageLocation": "chrome://snipe-newtab/",
  "HomepageIsNewTabPage": true,
  "NewTabPageLocation": "chrome://snipe-newtab/",
  "RestoreOnStartup": 4,
  "RestoreOnStartupURLs": ["chrome://snipe-newtab/"],
  "WelcomePageOnOSUpgradeEnabled": false,
  "DefaultBrowserSettingEnabled": false,
  "PasswordManagerEnabled": true
}
EOF
done
# initial_preferences next to the binary (Chromium reads this on first run)
if [[ -d /opt/snipebrowser/snipe ]]; then
  cat >/opt/snipebrowser/snipe/initial_preferences <<'EOF'
{
  "homepage": "chrome://snipe-newtab/",
  "homepage_is_newtabpage": true,
  "browser": {
    "show_home_button": true,
    "check_default_browser": false
  },
  "credentials_enable_service": true,
  "credentials_enable_autosave": true,
  "session": {
    "restore_on_startup": 4,
    "startup_urls": ["chrome://snipe-newtab/"]
  },
  "first_run_tabs": ["chrome://snipe-newtab/"],
  "distribution": {
    "skip_first_run_ui": true,
    "show_welcome_page": false,
    "import_history": true,
    "import_bookmarks": true,
    "import_saved_passwords": true,
    "import_search_engine": false,
    "make_chrome_default": false,
    "make_chrome_default_for_user": false,
    "suppress_first_run_default_browser_prompt": true,
    "do_not_create_desktop_shortcut": true,
    "do_not_create_quick_launch_shortcut": true
  }
}
EOF
  cp -f /opt/snipebrowser/snipe/initial_preferences \
    /opt/snipebrowser/snipe/master_preferences
fi
# Wrapper: skip welcome page; use libsecret so Login Data encrypts (needs gnome-keyring).
cat >/usr/bin/snipe <<'EOF'
#!/bin/sh
# Snipe Browser launcher — never open thorium.rocks/welcome on first run.
BIN=/opt/snipebrowser/snipe/snipe
NT=chrome://snipe-newtab/
# Seed First Run sentinel so Chromium treats profile as past first-run.
for d in "$HOME/.config/thorium" "$HOME/.config/snipe" "$HOME/.config/chromium"; do
  mkdir -p "$d"
  [ -e "$d/First Run" ] || : >"$d/First Run"
done
# Pass through URLs/flags; if none, open newtab.
has_url=0
for a in "$@"; do
  case "$a" in
    -*|about:blank) ;;
    *://*|*.*|file:*|http*|chrome:*|thorium:*) has_url=1; break ;;
  esac
done
# Prefer GNOME/libsecret store (same path as working fennel Chromebooks).
STORE=--password-store=gnome-libsecret
if [ "$has_url" -eq 0 ] && [ "$#" -eq 0 ]; then
  exec "$BIN" --no-first-run --no-default-browser-check --no-message-box "$STORE" "$NT"
fi
exec "$BIN" --no-first-run --no-default-browser-check --no-message-box "$STORE" "$@"
EOF
chmod 0755 /usr/bin/snipe
# Skel + default user: First Run already done (USB lab / new accounts)
for conf in thorium snipe chromium; do
  mkdir -p "/etc/skel/.config/$conf"
  : >"/etc/skel/.config/$conf/First Run"
  if id -u "${DEFAULT_USER:-snipe}" >/dev/null 2>&1; then
    home=$(getent passwd "${DEFAULT_USER:-snipe}" | cut -d: -f6)
    mkdir -p "$home/.config/$conf"
    : >"$home/.config/$conf/First Run"
    chown -R "${DEFAULT_USER:-snipe}:${DEFAULT_USER:-snipe}" "$home/.config/$conf" 2>/dev/null || true
  fi
done

# Secrets daemon (fennel 0.8.27) — required for Chromium password save/import on Linux.
echo "==> gnome-keyring secrets for Snipe Browser + WiFi"
mkdir -p /etc/xdg/autostart
cat >/etc/xdg/autostart/gnome-keyring-secrets.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=GNOME Keyring Secrets
Exec=/usr/bin/gnome-keyring-daemon --start --components=secrets
Hidden=false
X-GNOME-Autostart-enabled=true
X-LXQt-Need-Tray=false
OnlyShowIn=LXQt;XFCE;GNOME;Unity;MATE;
EOF
if [[ -f /etc/pam.d/login ]] && ! grep -q pam_gnome_keyring /etc/pam.d/login; then
  echo 'auth optional pam_gnome_keyring.so' >>/etc/pam.d/login
  echo 'session optional pam_gnome_keyring.so auto_start' >>/etc/pam.d/login
fi

# Ensure GTK file-chooser portal is preferred for Chromium on LXQt (no GNOME session).
echo "==> xdg-desktop-portal GTK file chooser for password CSV import"
mkdir -p /etc/xdg/xdg-desktop-portal
cat >/etc/xdg/xdg-desktop-portal/lxqt-portals.conf <<'EOF'
[preferred]
default=gtk
org.freedesktop.impl.portal.FileChooser=gtk
org.freedesktop.impl.portal.Secret=gnome-keyring
EOF
# Also cover generic / non-LXQt desktop id
cat >/etc/xdg/xdg-desktop-portal/portals.conf <<'EOF'
[preferred]
default=gtk
org.freedesktop.impl.portal.FileChooser=gtk
org.freedesktop.impl.portal.Secret=gnome-keyring
EOF
# User dirs (Downloads etc.) so the picker has sane start paths
if command -v xdg-user-dirs-update >/dev/null 2>&1; then
  if id -u "${DEFAULT_USER:-snipe}" >/dev/null 2>&1; then
    home=$(getent passwd "${DEFAULT_USER:-snipe}" | cut -d: -f6)
    su -s /bin/bash -c "xdg-user-dirs-update" "${DEFAULT_USER:-snipe}" 2>/dev/null || \
      XDG_CONFIG_HOME="$home/.config" HOME="$home" xdg-user-dirs-update 2>/dev/null || true
    chown -R "${DEFAULT_USER:-snipe}:${DEFAULT_USER:-snipe}" "$home" 2>/dev/null || true
  fi
fi

# Craft apps: NO dedicated ArtCraft menu — belong in Office / Graphics / Sound & Video.
# Vendor reverse-DNS .desktop IDs (ai.storyteller.*) are flaky in LXQt Fancy Menu; hide them
# and emit simple wordcraft.desktop / filmcraft.desktop / … launchers instead.
echo "==> Craft menu launchers (Office/Graphics/Video) — drop ArtCraft category"
rm -f /etc/xdg/menus/applications-merged/snipe-artcraft.menu \
      /usr/share/desktop-directories/snipe-artcraft.directory 2>/dev/null || true
mkdir -p /usr/share/applications
write_craft() {
  local id="$1" name="$2" gen="$3" execb="$4" icon="$5" cats="$6"
  # Prefer vendor icon name; fall back to absolute PNG if present.
  local icon_val="$icon"
  local ipath
  for sz in 128 64 48 256; do
    ipath="/usr/share/icons/hicolor/${sz}x${sz}/apps/${icon}.png"
    [[ -f "$ipath" ]] && { icon_val=$ipath; break; }
  done
  cat >"/usr/share/applications/${id}.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=${name}
GenericName=${gen}
Comment=${name}
Exec=${execb} %F
Icon=${icon_val}
Terminal=false
StartupNotify=true
Categories=${cats}
EOF
  chmod 0644 "/usr/share/applications/${id}.desktop"
}
# Hide vendor entries so Fancy Menu does not double-list / drop them into a dead ArtCraft bucket.
for desk in /usr/share/applications/ai.storyteller.*.desktop; do
  [[ -f "$desk" ]] || continue
  sed -i '/^NoDisplay=/d;/^Hidden=/d;/^Categories=/{s/;X-ArtCraft;/;/;s/X-ArtCraft;//}' "$desk" || true
  printf '\nNoDisplay=true\nHidden=true\n' >>"$desk"
  # Empty MimeType= breaks some menu parsers after snipe-fix-mime-defaults
  sed -i '/^MimeType=$/d' "$desk" || true
done
write_craft artcraft-launcher "ArtCraft Launcher" "App Launcher" artcraft-launcher \
  ai.storyteller.artcraft-launcher "Utility;"
write_craft wordcraft "WordCraft" "Word Processor" wordcraft \
  ai.storyteller.wordcraft "Office;WordProcessor;"
write_craft gridcraft "GridCraft" "Spreadsheet" gridcraft \
  ai.storyteller.gridcraft "Office;Spreadsheet;"
write_craft deckcraft "DeckCraft" "Presentation" deckcraft \
  ai.storyteller.deckcraft "Office;Presentation;"
write_craft pdfcraft "PdfCraft" "PDF Editor" pdfcraft \
  ai.storyteller.pdfcraft "Office;Viewer;"
write_craft photocraft "PhotoCraft" "Image Editor" photocraft \
  ai.storyteller.photocraft "Graphics;2DGraphics;RasterGraphics;Photography;"
write_craft vectorcraft "VectorCraft" "Vector Graphics Editor" vectorcraft \
  ai.storyteller.vectorcraft "Graphics;2DGraphics;VectorGraphics;"
write_craft designcraft "DesignCraft" "Page Layout" designcraft \
  ai.storyteller.designcraft "Graphics;Publishing;"
write_craft lightcraft "LightCraft" "Photo Library" lightcraft \
  ai.storyteller.lightcraft "Graphics;2DGraphics;RasterGraphics;Photography;"
write_craft cadcraft "CADCraft" "Computer-Aided Design" cadcraft \
  ai.storyteller.cadcraft "Graphics;Engineering;VectorGraphics;"
write_craft filmcraft "FilmCraft" "Video Editor" filmcraft \
  ai.storyteller.filmcraft "AudioVideo;Video;AudioVideoEditing;"
write_craft effectcraft "EffectCraft" "Motion Graphics" effectcraft \
  ai.storyteller.effectcraft "AudioVideo;Video;Graphics;2DGraphics;"
write_craft soundcraft "SoundCraft" "Digital Audio Workstation" soundcraft \
  ai.storyteller.soundcraft "AudioVideo;Audio;Midi;Mixer;Sequencer;Recorder;"

# Quicklaunch (bottom-left): Files + Snipe Browser + SnipeOffice + ArtCraft launcher.
if [[ -f /etc/xdg/lxqt/panel.conf ]]; then
  echo "==> LXQt quicklaunch → browser / office / artcraft"
  BROWSER_DESKTOP=/usr/share/applications/snipe.desktop
  OFFICE_DESKTOP=/usr/share/applications/snipeoffice.desktop
  ART_DESKTOP=/usr/share/applications/artcraft-launcher.desktop
  FILES_DESKTOP=/usr/share/applications/pcmanfm-qt.desktop
  awk -v files="$FILES_DESKTOP" -v browser="$BROWSER_DESKTOP" \
      -v office="$OFFICE_DESKTOP" -v art="$ART_DESKTOP" '
    BEGIN{inql=0}
    /^\[quicklaunch\]$/ {inql=1; print; print "alignment=Left"; print "apps\\1\\desktop=" files; print "apps\\2\\desktop=" browser; print "apps\\3\\desktop=" office; print "apps\\4\\desktop=" art; print "apps\\size=4"; print "type=quicklaunch"; next}
    /^\[/ {inql=0}
    inql {next}
    {print}
  ' /etc/xdg/lxqt/panel.conf >/etc/xdg/lxqt/panel.conf.new \
    && mv /etc/xdg/lxqt/panel.conf.new /etc/xdg/lxqt/panel.conf
fi

# Final panel.conf → skel/home (after logo + quicklaunch + iconTheme).
if [[ -f /etc/xdg/lxqt/panel.conf ]]; then
  sed -i 's/^iconTheme=.*/iconTheme=Papirus/' /etc/xdg/lxqt/panel.conf || true
  mkdir -p /etc/skel/.config/lxqt
  cp -f /etc/xdg/lxqt/panel.conf /etc/skel/.config/lxqt/panel.conf
  if id -u "$DEFAULT_USER" >/dev/null 2>&1; then
    home=$(getent passwd "$DEFAULT_USER" | cut -d: -f6)
    mkdir -p "$home/.config/lxqt"
    cp -f /etc/xdg/lxqt/panel.conf "$home/.config/lxqt/panel.conf"
    chown -R "$DEFAULT_USER:$DEFAULT_USER" "$home/.config/lxqt" 2>/dev/null || true
  fi
fi

# Re-pin MIME after Craft desktop rewrite (PDF→browser, images→lximage-qt, AV→VLC).
if [[ -x /usr/local/bin/snipe-fix-mime-defaults ]]; then
  /usr/local/bin/snipe-fix-mime-defaults --system || true
fi
gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true
gtk-update-icon-cache -f /usr/share/icons/Papirus 2>/dev/null || true
gtk-update-icon-cache -f /usr/share/icons/Papirus-Dark 2>/dev/null || true
update-desktop-database /usr/share/applications 2>/dev/null || true

# Wi‑Fi tray: NM daemon alone has no icon — autostart nm-applet.
mkdir -p /etc/xdg/autostart
cat >/etc/xdg/autostart/nm-applet.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Network Manager Applet
Comment=Wi-Fi / network tray
Exec=nm-applet
Icon=nm-device-wireless
Hidden=false
X-GNOME-Autostart-enabled=true
X-LXQt-Need-Tray=true
OnlyShowIn=LXQt;XFCE;GNOME;Unity;MATE;
EOF

# USB-lab Install shortcut (removed after eMMC install by snipe-install-internal).
if [[ -x /usr/local/bin/snipe-install-gui ]] || [[ -x /tmp/snipe-tools/snipe-install-gui ]]; then
  :
fi
mkdir -p /etc/skel/Desktop /usr/share/applications
cat >/usr/share/applications/snipe-install-internal.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Install SnipeOS for Chromebook
Comment=Wipe ChromeOS and install SnipeOS to internal storage (USB lab only)
Exec=/usr/local/bin/snipe-install-gui
Icon=system-software-install
Categories=System;Settings;
Terminal=false
EOF
cp -f /usr/share/applications/snipe-install-internal.desktop \
  /etc/skel/Desktop/Install-SnipeOS-for-Chromebook.desktop
chmod 0755 /etc/skel/Desktop/Install-SnipeOS-for-Chromebook.desktop
if id -u "$DEFAULT_USER" >/dev/null 2>&1; then
  home=$(getent passwd "$DEFAULT_USER" | cut -d: -f6)
  mkdir -p "$home/Desktop"
  cp -f /etc/skel/Desktop/Install-SnipeOS-for-Chromebook.desktop "$home/Desktop/"
  chown "$DEFAULT_USER:$DEFAULT_USER" "$home/Desktop/Install-SnipeOS-for-Chromebook.desktop" 2>/dev/null || true
  chmod 0755 "$home/Desktop/Install-SnipeOS-for-Chromebook.desktop" 2>/dev/null || true
fi
