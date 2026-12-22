#!/bin/sh
# SNS Anchor end-to-end check: services, ports, DNS routing, HTTP/HTTPS
# intercept, Tor, CA trust. Writes a text report to ~/Desktop.
OUT="${XDG_DESKTOP_DIR:-$HOME/Desktop}/SnipeOS-sns-$(date +%Y%m%d-%H%M%S).txt"
{
  echo "=== build / versions ==="
  uname -a
  grep PRETTY /etc/os-release
  cat /opt/sns/VERSION 2>/dev/null || echo "no /opt/sns/VERSION"
  echo

  echo "=== services (is-active) ==="
  for s in sns-anchor sns-anchor-net sns-anchor-trust tor systemd-resolved avahi-daemon; do
    printf '%-24s %s\n' "$s" "$(systemctl is-active "$s" 2>&1)"
  done
  echo
  echo "--- sns-anchor status ---"
  systemctl status sns-anchor --no-pager 2>&1 | head -12
  echo
  echo "--- sns-anchor-net status ---"
  systemctl status sns-anchor-net --no-pager 2>&1 | head -12
  echo

  echo "=== shipped unit files ==="
  echo "--- sns-anchor.service ---"
  cat /etc/systemd/system/sns-anchor.service 2>&1
  echo "--- sns-anchor-net.service ---"
  cat /etc/systemd/system/sns-anchor-net.service 2>&1
  echo

  echo "=== placeholders check (should be none) ==="
  grep -l '__[A-Z_]*__' /etc/systemd/system/sns-anchor*.service 2>/dev/null || echo "none"
  echo

  echo "=== listeners ==="
  echo "--- udp :53 (want anchor on 127.0.0.1:53, resolved on 127.0.0.53/54) ---"
  ss -ulnp 2>/dev/null | grep -E ':53[^0-9]' || echo "nothing on :53 udp"
  echo "--- tcp :80 :443 :9050 ---"
  ss -tlnp 2>/dev/null | grep -E ':(80|443|9050)[^0-9]' || echo "no :80/:443/:9050 tcp"
  echo

  echo "=== sns0 link ==="
  ip addr show sns0 2>&1
  echo "--- resolvectl status sns0 ---"
  resolvectl status sns0 2>&1 | head -15
  echo

  echo "=== resolv.conf chain ==="
  ls -l /etc/resolv.conf
  cat /etc/resolv.conf 2>&1 | head -8
  echo

  echo "=== DNS: direct to anchor (bypasses resolved) ==="
  dig +time=10 +tries=1 @127.0.0.1 snipesearch.dht 2>&1 | tail -12
  echo "--- normal name via anchor (should forward to resolved) ---"
  dig +short +time=10 +tries=1 @127.0.0.1 google.com 2>&1
  echo

  echo "=== DNS: via resolved (system path) ==="
  timeout 15 resolvectl query snipesearch.dht 2>&1
  timeout 15 resolvectl query snipesocial.dht 2>&1
  echo

  echo "=== registrar binding (is the name published?) ==="
  curl -s --max-time 15 "https://sns.snipesearch.net/binding?name=snipesearch.dht" 2>&1 | head -c 2000
  echo
  curl -s --max-time 15 "https://sns.snipesearch.net/binding?name=snipesocial.dht" 2>&1 | head -c 2000
  echo

  echo "=== HTTP intercept (port 80) ==="
  curl -sv --max-time 15 http://snipesearch.dht/ 2>&1 | head -20
  echo

  echo "=== HTTPS intercept (port 443, shows cert chain) ==="
  curl -svk --max-time 15 https://snipesearch.dht/ 2>&1 | head -30
  echo

  echo "=== .onion path ==="
  systemctl is-active tor 2>&1
  ss -tlnp 2>/dev/null | grep ':9050' || echo "no tor socks on :9050"
  dig +time=15 +tries=1 @127.0.0.1 duckduckgogg42xjoc72x3sjasowoarfbgcmvfimaftt6twagswzczad.onion 2>&1 | tail -10
  echo

  echo "=== CA / trust ==="
  ls -la /opt/sns/anchor/ca/ 2>&1
  echo "--- trust service ---"
  systemctl status sns-anchor-trust --no-pager 2>&1 | head -10
  echo "--- system trust store ---"
  ls /usr/local/share/ca-certificates/ 2>/dev/null | grep -i sns || echo "no sns cert in /usr/local/share/ca-certificates"
  trust list 2>/dev/null | grep -i -A2 sns | head -10
  echo "--- firefox policy ---"
  cat /etc/firefox/policies/policies.json 2>&1
  echo "--- firefox DoH pref (want 0 or 5) ---"
  grep -h 'network.trr.mode' "$HOME"/.mozilla/firefox/*/prefs.js 2>/dev/null || echo "no trr.mode pref set (default off is ok)"
  echo

  echo "=== anchor log tail ==="
  tail -40 /opt/sns/anchor.log 2>&1
  echo

  echo "=== journal: sns-anchor ==="
  journalctl -u sns-anchor -n 40 --no-pager 2>&1
  echo "=== journal: sns-anchor-net ==="
  journalctl -u sns-anchor-net -n 20 --no-pager 2>&1
  echo "=== journal: resolved (dht lines) ==="
  journalctl -u systemd-resolved -n 200 --no-pager 2>&1 | grep -iE 'dht|onion|sns0' | tail -20
} >"$OUT" 2>&1
echo "Wrote $OUT"
