#!/bin/bash
set -euo pipefail
cd /build/kodi
python3 - <<'PY'
from pathlib import Path
p = Path('debian/rules')
t = p.read_text()
old = """override_dh_shlibdeps:
\tdh_shlibdeps -a \\
\t\t-l$(CURDIR)/debian/kodi-bin/usr/lib/*/kodi/system/players/dvdplayer
"""
new = """override_dh_shlibdeps:
\tdh_shlibdeps -a \\
\t\t-l$(CURDIR)/debian/kodi-bin/usr/lib/*/kodi/system/players/dvdplayer \\
\t\t-- --ignore-missing-info
"""
if old not in t:
    if '--ignore-missing-info' in t:
        print('kodi: dh_shlibdeps already patched')
    else:
        raise SystemExit('dh_shlibdeps override block not found')
else:
    p.write_text(t.replace(old, new, 1))
    print('kodi: patched dh_shlibdeps --ignore-missing-info')
PY
export DEB_BUILD_OPTIONS='nocheck parallel=2'
export DEBFULLNAME='SnipeOS-PPC Builder'
export DEBEMAIL='builder@snipeos.local'
export EMAIL='builder@snipeos.local'
export MAKEFLAGS='-j2'
dpkg-buildpackage -b -us -uc -d -nc
echo FINISH_OK
ls -lh ../*.deb | head -50
