-----BEGIN PGP SIGNED MESSAGE-----
Hash: SHA512

Format: 3.0 (quilt)
Source: onednn
Binary: libdnnl-dev, libdnnl3.6
Architecture: amd64 arm64 ppc64el s390x riscv64 loong64
Version: 3.14.2+ds-1
Maintainer: Debian Deep Learning Team <debian-ai@lists.debian.org>
Uploaders: Mo Zhou <lumin@debian.org>, Shengqi Chen <harry@debian.org>
Homepage: https://github.com/oneapi-src/oneDNN
Standards-Version: 4.7.2
Vcs-Browser: https://salsa.debian.org/deeplearning-team/onednn
Vcs-Git: https://salsa.debian.org/deeplearning-team/onednn.git
Testsuite: autopkgtest
Testsuite-Triggers: clang, g++, gcc, libc6-dev, ocl-icd-opencl-dev
Build-Depends: cmake, debhelper-compat (= 13), ninja-build, libkleidiai-dev (>= 1.32.0~) [arm64], libtbb-dev, libspdlog-dev, libgtest-dev, libsimde-dev (>= 0.7.0), opencl-c-headers
Package-List:
 libdnnl-dev deb libdevel optional arch=amd64,arm64,ppc64el,s390x,riscv64,loong64
 libdnnl3.6 deb libs optional arch=amd64,arm64,ppc64el,s390x,riscv64,loong64
Checksums-Sha1:
 2e4cca32480d31375cb6dc46db6e256a43bc15a0 10371532 onednn_3.14.2+ds.orig.tar.xz
 e37ff493dfdbdc6e79a5ff86e40203ea1c3a2ce0 15048 onednn_3.14.2+ds-1.debian.tar.xz
Checksums-Sha256:
 c2769094a8dbdb9b2fdfb3b78f2293d97d7a2be251e033fbf851cb619a8a4cc3 10371532 onednn_3.14.2+ds.orig.tar.xz
 664dcb70c9cbfa3360913827cd36f6c6a95b9f12c7f4109fe3a6ec8790a453b6 15048 onednn_3.14.2+ds-1.debian.tar.xz
Files:
 9c4e384c7339efaee10b688bc484112b 10371532 onednn_3.14.2+ds.orig.tar.xz
 5d077ed350a0f042aaa58e258b807288 15048 onednn_3.14.2+ds-1.debian.tar.xz

-----BEGIN PGP SIGNATURE-----

iQEzBAEBCgAdFiEExq6D0hxncEPaPayX+GQ1dHE8m64FAmrvDoUACgkQ+GQ1dHE8
m67vcgf+ID3LAmIVhiathuys5F3HeuY684ld3aWt98TsJttFogPxOQOwgKs1GwJp
pAWZyXF1X/pK3u4FUpdj9TwdWRvHpiB12xyo9hPnXTYbR8g1qpoiyxJyztXvKLEN
OCWmr5eD6ov+0sOSv9cvMjUr4WvqbcJn2gWuqBz8/E3CD2iM2+xDg9CD9TDvMSkx
15k/We0D7kV6G1dtU3XVkySi7KBgzh0DcGQzUVRMoWwpWjw7VvPypAfvs+HOnGbV
MB/fzaCgcpmqgxXvePuCCbHUL/eHkRk/ULnRBWl5FYP0sVY2A/PcNBBt9VWhpkVz
YL1HkkFXkBvOWMKwXoD49FKnTOiehg==
=CPVt
-----END PGP SIGNATURE-----
