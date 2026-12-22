# SnipeOS Plymouth theme (`snipeos-logo`)

Assembled by `node .svgtools/assemble-plymouth-theme.mjs`.

## Layout (installed path)

```text
/usr/share/plymouth/themes/snipeos-logo/
├── snipeos-logo.plymouth      # default theme entry
├── bgrt/bgrt.plymouth         # same assets, BGRT-oriented name
└── spinner/                   # ImageDir for two-step module
    ├── throbber-0001.png …
    ├── watermark.png
    ├── bgrt-fallback.png
    └── lock/entry/… (optional)
```

Requires `plymouth-theme-spinner` (provides `two-step` module).
