-----BEGIN PGP SIGNED MESSAGE-----
Hash: SHA512

Format: 3.0 (quilt)
Source: thunderbird
Binary: thunderbird, lightning, thunderbird-l10n-all, thunderbird-l10n-ar, thunderbird-l10n-ast, thunderbird-l10n-be, thunderbird-l10n-bg, thunderbird-l10n-br, thunderbird-l10n-ca, thunderbird-l10n-cak, thunderbird-l10n-cs, thunderbird-l10n-cy, thunderbird-l10n-da, thunderbird-l10n-de, thunderbird-l10n-dsb, thunderbird-l10n-el, thunderbird-l10n-en-gb, thunderbird-l10n-es-ar, thunderbird-l10n-es-es, thunderbird-l10n-et, thunderbird-l10n-eu, thunderbird-l10n-fi, thunderbird-l10n-fr, thunderbird-l10n-fy-nl, thunderbird-l10n-ga-ie, thunderbird-l10n-gd, thunderbird-l10n-gl, thunderbird-l10n-he, thunderbird-l10n-hr, thunderbird-l10n-hsb, thunderbird-l10n-hu, thunderbird-l10n-hy-am, thunderbird-l10n-id, thunderbird-l10n-is, thunderbird-l10n-it, thunderbird-l10n-ja, thunderbird-l10n-ka, thunderbird-l10n-kab, thunderbird-l10n-kk, thunderbird-l10n-ko, thunderbird-l10n-lt, thunderbird-l10n-ms, thunderbird-l10n-nb-no, thunderbird-l10n-nl, thunderbird-l10n-nn-no, thunderbird-l10n-pl,
 thunderbird-l10n-pt-br, thunderbird-l10n-pt-pt, thunderbird-l10n-rm, thunderbird-l10n-ro, thunderbird-l10n-ru, thunderbird-l10n-si, thunderbird-l10n-sk, thunderbird-l10n-sl, thunderbird-l10n-sq, thunderbird-l10n-sr, thunderbird-l10n-sv-se, thunderbird-l10n-tr, thunderbird-l10n-uk, thunderbird-l10n-uz, thunderbird-l10n-vi, thunderbird-l10n-zh-cn,
 thunderbird-l10n-zh-tw
Architecture: amd64 arm64 i386 mips64el ppc64el s390x ppc64 all
Version: 1:78.12.0-1
Maintainer: Carsten Schoenert <c.schoenert@t-online.de>
Uploaders:  Christoph Goehre <chris@sigxcpu.org>,
Homepage: https://www.thunderbird.net/
Standards-Version: 4.5.1
Vcs-Browser: https://salsa.debian.org/mozilla-team/thunderbird
Vcs-Git: https://salsa.debian.org/mozilla-team/thunderbird.git
Testsuite: autopkgtest
Testsuite-Triggers: xauth, xvfb
Build-Depends: autoconf2.13, bash-completion, bzip2, cargo (>= 0.42), cbindgen (>= 0.14), clang, debhelper (>= 10.2.5~), dh-apparmor, dh-exec, dpkg (>= 1.16.18~), dpkg-dev (>= 1.16.18~), libasound2-dev [linux-any], libatk-adaptor, libbotan-2-dev (>= 2.8.0), libbz2-dev, libcairo2-dev (>= 1.10.2-1.1~), libclang-dev, libdbus-glib-1-dev (>= 0.60), libevent-dev (>= 1.4.1), libffi-dev, libfontconfig1-dev, libglib2.0-dev (>= 2.22.0), libgtk2.0-dev, libgtk-3-dev (>= 3.4), libjson-c-dev (>= 0.11), libhunspell-dev (>= 1.5.1~), libicu-dev (>= 64.1~), libidl-dev (>= 0.8.0), libiw-dev [linux-any], libnotify-dev, libnspr4-dev (>= 2:4.25~), libpng-dev, libpulse-dev, libreadline-dev, librust-toml-dev, libstartup-notification0-dev, libvpx-dev (>= 1.5.0), libx11-dev, libx11-xcb-dev, libxau-dev, libxft-dev, libxt-dev, llvm-dev, mesa-common-dev, nodejs (>= 10.19.0), python3, rustc (>= 1.41), unzip, yasm (>= 1.1), zip, zlib1g-dev
Package-List:
 lightning deb oldlibs optional arch=all
 thunderbird deb mail optional arch=amd64,arm64,i386,mips64el,ppc64el,s390x,ppc64
 thunderbird-l10n-all deb metapackages optional arch=all
 thunderbird-l10n-ar deb localization optional arch=all
 thunderbird-l10n-ast deb localization optional arch=all
 thunderbird-l10n-be deb localization optional arch=all
 thunderbird-l10n-bg deb localization optional arch=all
 thunderbird-l10n-br deb localization optional arch=all
 thunderbird-l10n-ca deb localization optional arch=all
 thunderbird-l10n-cak deb localization optional arch=all
 thunderbird-l10n-cs deb localization optional arch=all
 thunderbird-l10n-cy deb localization optional arch=all
 thunderbird-l10n-da deb localization optional arch=all
 thunderbird-l10n-de deb localization optional arch=all
 thunderbird-l10n-dsb deb localization optional arch=all
 thunderbird-l10n-el deb localization optional arch=all
 thunderbird-l10n-en-gb deb localization optional arch=all
 thunderbird-l10n-es-ar deb localization optional arch=all
 thunderbird-l10n-es-es deb localization optional arch=all
 thunderbird-l10n-et deb localization optional arch=all
 thunderbird-l10n-eu deb localization optional arch=all
 thunderbird-l10n-fi deb localization optional arch=all
 thunderbird-l10n-fr deb localization optional arch=all
 thunderbird-l10n-fy-nl deb localization optional arch=all
 thunderbird-l10n-ga-ie deb localization optional arch=all
 thunderbird-l10n-gd deb localization optional arch=all
 thunderbird-l10n-gl deb localization optional arch=all
 thunderbird-l10n-he deb localization optional arch=all
 thunderbird-l10n-hr deb localization optional arch=all
 thunderbird-l10n-hsb deb localization optional arch=all
 thunderbird-l10n-hu deb localization optional arch=all
 thunderbird-l10n-hy-am deb localization optional arch=all
 thunderbird-l10n-id deb localization optional arch=all
 thunderbird-l10n-is deb localization optional arch=all
 thunderbird-l10n-it deb localization optional arch=all
 thunderbird-l10n-ja deb localization optional arch=all
 thunderbird-l10n-ka deb localization optional arch=all
 thunderbird-l10n-kab deb localization optional arch=all
 thunderbird-l10n-kk deb localization optional arch=all
 thunderbird-l10n-ko deb localization optional arch=all
 thunderbird-l10n-lt deb localization optional arch=all
 thunderbird-l10n-ms deb localization optional arch=all
 thunderbird-l10n-nb-no deb localization optional arch=all
 thunderbird-l10n-nl deb localization optional arch=all
 thunderbird-l10n-nn-no deb localization optional arch=all
 thunderbird-l10n-pl deb localization optional arch=all
 thunderbird-l10n-pt-br deb localization optional arch=all
 thunderbird-l10n-pt-pt deb localization optional arch=all
 thunderbird-l10n-rm deb localization optional arch=all
 thunderbird-l10n-ro deb localization optional arch=all
 thunderbird-l10n-ru deb localization optional arch=all
 thunderbird-l10n-si deb localization optional arch=all
 thunderbird-l10n-sk deb localization optional arch=all
 thunderbird-l10n-sl deb localization optional arch=all
 thunderbird-l10n-sq deb localization optional arch=all
 thunderbird-l10n-sr deb localization optional arch=all
 thunderbird-l10n-sv-se deb localization optional arch=all
 thunderbird-l10n-tr deb localization optional arch=all
 thunderbird-l10n-uk deb localization optional arch=all
 thunderbird-l10n-uz deb localization optional arch=all
 thunderbird-l10n-vi deb localization optional arch=all
 thunderbird-l10n-zh-cn deb localization optional arch=all
 thunderbird-l10n-zh-tw deb localization optional arch=all
Checksums-Sha1:
 d8256d9abfc0e17b273b2f63d4d41e0dc5a62e6f 11810664 thunderbird_78.12.0.orig-thunderbird-l10n.tar.xz
 dff74609dd7645162306253a7964aac41afc2e9c 372406556 thunderbird_78.12.0.orig.tar.xz
 96a500bea0071fbf02674ffa27e353463fe7729a 706612 thunderbird_78.12.0-1.debian.tar.xz
Checksums-Sha256:
 65fd842bd73b0a6845a61d31c7ccf4687d90509414a1a160dea1236f55e666ca 11810664 thunderbird_78.12.0.orig-thunderbird-l10n.tar.xz
 0db5581a864e7b6e3137cf0582d027f61eace850c174c127fdd1938fff0ff42c 372406556 thunderbird_78.12.0.orig.tar.xz
 6022484bd5ed88d495a84b2c1b5103f22faa07d2e71da291d73f7fff3eaffd65 706612 thunderbird_78.12.0-1.debian.tar.xz
Files:
 e110406293cfc2f269b38b1ae94957e7 11810664 thunderbird_78.12.0.orig-thunderbird-l10n.tar.xz
 f76dbe489e102e1459b25e5b79072e27 372406556 thunderbird_78.12.0.orig.tar.xz
 3f86848f84e888da36cf7973dc372778 706612 thunderbird_78.12.0-1.debian.tar.xz

-----BEGIN PGP SIGNATURE-----

iQIzBAEBCgAdFiEEtw38bxNP7PwBHmKqgwFgFCUdHbAFAmDykSAACgkQgwFgFCUd
HbAfHg/+MB6kV8Jbtd0ShvZVmhSPdwMrh+yWd9nIDDld+UNL3JQBpZmT7FVpE0Y0
ZnA8fqDRJsPuqCFJZit6uzkudxCWb8o6+M8WYjjXzHMENLQ+y5UTt8c1kEhGkefN
lTCWzGA9rHn7uaMp5h5spOKQNMXhfBCUSKkVNk4aDfKUXc2nZ1Hq0Z2rXHk5h0UD
Wp4vp3gbKsZvoQRso8osZ1vgL+4NHgfHUSBao+9xyPj7NiM/lVmk9gyd+Gubi/GX
z70MjytVHg7Aou0aK7a9H1hmNhNqRg0pzKMUlf/5Csc3N+SGhCzoTxSoCQMuhhGC
5PfG8OlDM1YE/F6K284CmdmL2eAxDvmDxqGCihsaLN2eJS5lXfz7cdVOAge8nqx3
7dktFs+/pyiiCEn3gTlcEfTXui344UyWQYCFSlZ4Jm59LYKDyO6MsTsezPoBUf3h
K3J/L5BYe1D/1G9dJhReiYPiVEmG406JJmKHQAKpiFXnQ3z3quMyRER8+v4LHcuC
f1pRitzkUD9wLtnPIaw11Vagr3eMgXYSbxlpy8kPaoH0k/Cc4PyEeOPQ/+cEfSKd
he8jbM0JSdz4fjY1OnKUj66JKndufFilrmj91jfVp93eyMC0EdGD5neKugrF4NKo
IbT2LtbMc4RhLXG8r/uQhIrXtnL7OUW3wFm8Lak1Uhk8P2G1ZH4=
=r+nm
-----END PGP SIGNATURE-----
