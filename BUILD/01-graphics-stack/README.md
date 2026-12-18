# Compile gap 01 — graphics stack (first system-level gap)

**Target arches:** big-endian `powerpc` (32-bit) and `ppc64` (64-bit / G5). **Never** `ppc64el`.

These four bullseye day-1 packages have **no exact BE binaries** on snapshot because Debian **gated them to x86** in `debian/control` (or never emitted the binary on non-x86). Day-1 parity therefore requires **our own builds**.

| Binary (inventory exact) | Source | Why missing on BE | Compile action |
|--------------------------|--------|-------------------|----------------|
| `libdrm-intel1` `2.4.104-1` | `libdrm` `2.4.104-1` | `Architecture: amd64 i386 … x32` only | Widen to `linux-any` (or add `powerpc ppc64`); rebuild libdrm; keep version `2.4.104-1` |
| `xserver-xorg-input-wacom` `0.34.99.1-1+b1` | `xf86-input-wacom` `0.34.99.1-1` | Exact **`+b1`** is an amd64 binNMU; BE exists only as **`0.34.99.1-1`** | Rebuild from source for `powerpc`/`ppc64`; version will be `0.34.99.1-1` unless we deliberately binNMU to `+b1` |
| `xserver-xorg-video-intel` `2:2.99.917+git20200714-1+b1` | same name `2:2.99.917+git20200714-1` | `Architecture: amd64 i386 … x32` only | Patch Architecture → include `powerpc ppc64`; rebuild |
| `xserver-xorg-video-vmware` `1:13.3.0-3` | same | `Architecture: any-amd64 any-i386` only | Patch Architecture → `linux-any` or add BE arches; rebuild |

## Hardware honesty (still compile for parity)

- **Intel** DRM / xf86-video-intel: no Intel GPU on Power Macs. Ship for **inventory parity** / chroot completeness, not G5 acceleration.
- **VMware** video: useful if we ever run the image under a hypervisor that exposes that ABI; still a packaging gap vs amd64 day-1.
- **Wacom**: real input stack; worth having on BE.

## Layout

| Path | Purpose |
|------|---------|
| `sources/` | Exact `.dsc` + orig + debian tarballs from snapshot |
| `patches/` | Architecture / rules patches for BE |
| `docker/` | BE build images (cross or QEMU user `ppc`/`ppc64`) |
| `out/powerpc/` `out/ppc64/` | Built `.deb`s (exact versions) |
| `STATUS.tsv` | per-package compile status |

## Build (Docker)

Image: `snipeos-ppc-be-builder:bookworm`  
Chroots: Docker volume `snipeos-ppc-be-chroots` (Debian Ports sid under QEMU)  
Binfmt: `qemu-ppc` + `qemu-ppc64` (via `aptman/qus`) — **not** `ppc64le`

```bash
cd artifacts/bullseye-ppc-be/compile-gaps/01-graphics-stack

# First package (recommended): wacom on G5-native ppc64
./docker/build-be.sh ppc64 wacom
./docker/build-be.sh powerpc wacom

# Remaining gap packages
./docker/build-be.sh ppc64 libdrm
./docker/build-be.sh ppc64 video-intel
./docker/build-be.sh ppc64 video-vmware
# or: ./docker/build-be.sh ppc64 all
```

Outputs land in `out/ppc64/` and `out/powerpc/` — only `_*_{powerpc,ppc64,all}.deb`.
