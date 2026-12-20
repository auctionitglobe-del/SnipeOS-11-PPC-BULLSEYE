-----BEGIN PGP SIGNED MESSAGE-----
Hash: SHA512

Format: 3.0 (quilt)
Source: x265
Binary: x265, libx265-dev, libx265-215, libx265-doc
Architecture: any all
Version: 4.1-2
Maintainer: Debian Multimedia Maintainers <debian-multimedia@lists.debian.org>
Uploaders: Sebastian Ramacher <sramacher@debian.org>
Homepage: https://bitbucket.org/multicoreware/x265_git
Standards-Version: 4.7.0
Vcs-Browser: https://salsa.debian.org/multimedia-team/x265
Vcs-Git: https://salsa.debian.org/multimedia-team/x265.git
Testsuite: autopkgtest
Testsuite-Triggers: ffmpeg
Build-Depends: debhelper-compat (= 13), cmake, git, libnuma-dev [amd64 arm64 i386 mips mips64 mips64el mipsel powerpc ppc64el], nasm [amd64], ninja-build
Build-Depends-Indep: dh-sequence-sphinxdoc, python3-sphinx, python3-sphinx-rtd-theme
Package-List:
 libx265-215 deb libs optional arch=any
 libx265-dev deb libdevel optional arch=any
 libx265-doc deb doc optional arch=all
 x265 deb video optional arch=any
Checksums-Sha1:
 d1835e9cc26961689772be18ee71c3a534d79b74 1113508 x265_4.1.orig.tar.xz
 fa08c6501010fd0273324a00da2c8c6258463116 13920 x265_4.1-2.debian.tar.xz
Checksums-Sha256:
 85abb8a850000bf693947459c42a666a3ecd6de10a2ac6b3c6647554b14d3270 1113508 x265_4.1.orig.tar.xz
 05daa2bd9395f3e5cc6eed64aa47c044856b38a3dab12cd59008d60ec9f8c3cb 13920 x265_4.1-2.debian.tar.xz
Files:
 99a771fd5c390624d5a773128fe01527 1113508 x265_4.1.orig.tar.xz
 f0b6f47017700e651acd62821a345f47 13920 x265_4.1-2.debian.tar.xz

-----BEGIN PGP SIGNATURE-----

iHUEARYKAB0WIQRCYn6EHZln2oPh+pAhk2s2YA/NiQUCZ5BCGwAKCRAhk2s2YA/N
iR65AP9+Eo4xG22wsuygsgvDM0ZKDbkzgI0NwVjcJIYi9ngQDwD/Wu8p/iiY1VQp
LgEAJr7FHg3+GkoyuBZIpD4Fi0OpjA8=
=jcZr
-----END PGP SIGNATURE-----
