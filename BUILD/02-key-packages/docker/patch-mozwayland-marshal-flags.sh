#!/bin/bash
# Tip libwayland headers call wl_proxy_marshal_flags; TB78 mozwayland stubs omit them.
set -euo pipefail
f=/build/thunderbird/widget/gtk/mozwayland/mozwayland.c
test -f "$f"
if grep -q 'wl_proxy_marshal_flags' "$f"; then
  echo "already patched: $f"
  exit 0
fi
cp -a "$f" "$f.pre-marshal-flags"
python3 - <<'PY'
from pathlib import Path
p = Path("/build/thunderbird/widget/gtk/mozwayland/mozwayland.c")
text = p.read_text()
needle = """MOZ_EXPORT struct wl_proxy* wl_proxy_marshal_array_constructor_versioned(
    struct wl_proxy* proxy, uint32_t opcode, union wl_argument* args,
    const struct wl_interface* interface, uint32_t version) {
  return NULL;
}
"""
insert = needle + """
/* wayland >= 1.20 — tip headers inline to these; provide runtime stubs like the rest */
MOZ_EXPORT struct wl_proxy* wl_proxy_marshal_flags(
    struct wl_proxy* proxy, uint32_t opcode,
    const struct wl_interface* interface, uint32_t version, uint32_t flags,
    ...) {
  return NULL;
}

MOZ_EXPORT struct wl_proxy* wl_proxy_marshal_array_flags(
    struct wl_proxy* proxy, uint32_t opcode,
    const struct wl_interface* interface, uint32_t version, uint32_t flags,
    union wl_argument* args) {
  return NULL;
}
"""
if needle not in text:
    raise SystemExit("anchor not found in mozwayland.c")
p.write_text(text.replace(needle, insert, 1))
print("patched mozwayland.c with marshal_flags stubs")
PY
grep -n 'wl_proxy_marshal_flags' "$f"
