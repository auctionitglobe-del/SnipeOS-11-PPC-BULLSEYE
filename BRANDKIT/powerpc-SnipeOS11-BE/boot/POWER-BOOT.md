# Power boot vs x86 SnipeOS

SnipeOS 11 PPC BE keeps the same splash **art** (`splash.svg`, GRUB background, Plymouth theme) and uses Power firmware instead of PC bootloaders.

| x86 SnipeOS | SnipeOS 11 PPC BE |
|---|---|
| isolinux / vesamenu `splash.png` | not used |
| `grub-efi-amd64` + shim | not used |
| BIOS GRUB `grub-pc` | not used |
| — | Open Firmware |
| — | `grub-ieee1275` and/or `grub-ieee1275-bin` |
| — | `petitboot` on POWER machines that provide it |
| — | `yaboot` on older 32-bit PowerPC |

Plymouth (`snipeos-logo`) still applies once the kernel has a framebuffer. GRUB background files under `boot/grub-installed/` are the same JPEGs as x86; install them through `/etc/default/grub.d/50_snipeos.cfg` when GRUB is the bootloader.

Never target `ppc64el`.
