-----BEGIN PGP SIGNED MESSAGE-----
Hash: SHA256

Format: 3.0 (quilt)
Source: bash
Binary: bash, bash-static, bash-builtins, bash-doc
Architecture: any all
Version: 5.1-2
Maintainer: Matthias Klose <doko@debian.org>
Homepage: http://tiswww.case.edu/php/chet/bash/bashtop.html
Standards-Version: 4.5.1
Vcs-Browser: https://code.launchpad.net/~doko/+junk/pkg-bash-debian
Vcs-Bzr: http://bazaar.launchpad.net/~doko/+junk/pkg-bash-debian
Build-Depends: autoconf, autotools-dev, bison, libncurses5-dev, texinfo, texi2html, debhelper (>= 11), gettext, sharutils, locales <!nocheck>, time <!nocheck>, xz-utils, dpkg-dev (>= 1.16.1)
Build-Depends-Indep: texlive-latex-base, ghostscript, texlive-fonts-recommended, man2html-base
Build-Conflicts: r-base-core
Package-List:
 bash deb shells required arch=any essential=yes
 bash-builtins deb utils optional arch=any
 bash-doc deb doc optional arch=all
 bash-static deb shells optional arch=any
Checksums-Sha1:
 b0039f7528b9c649c16982ea942d7054cfe06938 5802740 bash_5.1.orig.tar.xz
 757236ce77d92b98cac0ee4a3cd418c3ec770d12 90660 bash_5.1-2.debian.tar.xz
Checksums-Sha256:
 d5eeee4f953c09826409d572e2e8996a2140d67eb8f382ce1f3a9d23883ad696 5802740 bash_5.1.orig.tar.xz
 b41f4a62e613ccffbef6032eee4d671bf82cdb00472c452fcb0c510a1503710c 90660 bash_5.1-2.debian.tar.xz
Files:
 6ddb13b6111f601db08fc7c72afa0263 5802740 bash_5.1.orig.tar.xz
 9d0cbd5f463f461c840c95f62a64d61b 90660 bash_5.1-2.debian.tar.xz

-----BEGIN PGP SIGNATURE-----

iQJEBAEBCAAuFiEE1WVxuIqLuvFAv2PWvX6qYHePpvUFAl/xk9cQHGRva29AZGVi
aWFuLm9yZwAKCRC9fqpgd4+m9TDYEACJvRXxN612/qIPl2xwvcRkpaVA6PYGoq71
mWs73TSxUPlicbnx9GMli+RLIFKjQVik4Yd5U1Fy1vGmWR/mUQ4ou501sni1kE/e
t5Yq+sV1QO+14SQQ7zU7gPJvIjUv4PxnGLsvt5uRiHc3DM3/lgH811InFDxrEj5G
F9E5ujVXPVUnhqZHIXTdP1uyIwZBkS8u3ztBk/tx6fqJj1CSar2zGL1LF10vCDht
sZS3kAH43DcmG0o2hicV+Qkd1JBo/4Tiib/lKs1e0ulc1GCNh/Z+GKEM26d5QJk7
Jq9TD5P8y6Yu46WZy856U9uBMeRdeOQ4r434uN1U9ZK4ujP6+k9CKfKLOZ4AS6T4
VReuhNwIfl9UCH6PVx7ZdCzFCk2ea7QMGD2zTNN4VCftcwzRQTy0F1Jm5/OhUyo8
VEAHkK6JXwKe8vRPLsVy7WHmqZfi1nK4VxhifegKffwUVv8Oo/lEnuHhoKmBdlCd
tTQRcCc0+un3csFMPC00wvBTHptfe9zz167lLSGDnx0rZAEvnspCCPEqCoq/2rsw
0zeKesh7a2VN3C9WAZNE1TpFZLGBZNC6tLyVeTU6Qx6AhNyjcZjWJHa1JSMS9OpL
inYkhqu/aUcsoX/1brKP9HCF4zh4lmIRpj4TEgUsTyPPkVxvQylfhDj342BR5LSz
SHe2OkQP+A==
=SA8F
-----END PGP SIGNATURE-----
