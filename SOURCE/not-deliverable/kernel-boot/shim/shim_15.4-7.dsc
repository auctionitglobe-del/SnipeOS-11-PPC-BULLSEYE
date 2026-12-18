-----BEGIN PGP SIGNED MESSAGE-----
Hash: SHA256

Format: 3.0 (quilt)
Source: shim
Binary: shim-unsigned, shim-helpers-amd64-signed-template, shim-helpers-i386-signed-template, shim-helpers-arm64-signed-template
Architecture: amd64 arm64 i386
Version: 15.4-7
Maintainer: Debian EFI team <debian-efi@lists.debian.org>
Uploaders: Steve Langasek <vorlon@debian.org>, Steve McIntyre <93sam@debian.org>
Standards-Version: 4.4.1
Vcs-Browser: https://salsa.debian.org/efi-team/shim
Vcs-Git: https://salsa.debian.org/efi-team/shim.git
Build-Depends: debhelper-compat (= 12), gnu-efi (>= 3.0u), sbsigntool, openssl, libelf-dev, gcc-10, dos2unix, pesign (>= 0.112-5), xxd
Package-List:
 shim-helpers-amd64-signed-template deb admin optional arch=amd64
 shim-helpers-arm64-signed-template deb admin optional arch=arm64
 shim-helpers-i386-signed-template deb admin optional arch=i386
 shim-unsigned deb admin optional arch=amd64,arm64,i386
Checksums-Sha1:
 d70485792a300bfa66f551adf7ae766451dfe7c0 1260475 shim_15.4.orig.tar.bz2
 eecfc6b50ccf9f5051f57ccb15a0a96420717146 34084 shim_15.4-7.debian.tar.xz
Checksums-Sha256:
 8344473dd10569588b8238a4656b8fab226714eea9f5363f8c410aa8a5090297 1260475 shim_15.4.orig.tar.bz2
 197e268b07b28eda3a007cdbf8856fa51459982de3e2f1678b92047cb3f20396 34084 shim_15.4-7.debian.tar.xz
Files:
 e47302f0302e90503ecbfa31ad4ed8fa 1260475 shim_15.4.orig.tar.bz2
 920b7b8ebb93d0f4c1763423fac8b31a 34084 shim_15.4-7.debian.tar.xz

-----BEGIN PGP SIGNATURE-----

iQJFBAEBCAAvFiEEzrtSMB1hfpEDkP4WWHl5VzRCaE4FAmDsB78RHDkzc2FtQGRl
Ymlhbi5vcmcACgkQWHl5VzRCaE7maxAAtbRb3rU3Q3mlriZ4k+0nfdltOHa/CAyn
uO5rbOf1JuLE23eQZzFMQOcDcJjJ0eKXDMa534PULhRL2gpT+YCr2CRGHNrWNHnl
EqF69mkYPyJ73W6jQiQd0PqvrHIHNZSTuqlTyaBE/c5n1gfz6HQbWcU2M+L92WOt
S7jA3He/oASHpKQ0Bwbx4d9FOQtUxcua9cY3Io72II6uAprlY1eakNpfVT79EL97
5aHiliTR2RUyOk1D/E0Mxpuel1Cuq6hjKtBYHWa+fCC3Wf3ghJNt9iznlhtTpLio
+8iyDYncQnqqads3hmQM/h0pw0Jn2YxZOSsIGKlrmTitRy1jl7TY0UWB1/BItzoJ
Gvm9o8nbgykVoE4Qtw8ga3gSxiTWuXqnnRduEVn3ils96L6otry+MDVoSF5jPWfB
rR2Qg5FqWcGOvEND14rGI3gIzGbyN67B2pYMwQVqsomKKI/l6IafZ86jG8bKjN51
NMb2J+wmcnA5wDz6gIue2+nknHmmNsqdLzWxiEBl8j21+Cghl304JweEpM0yHHNf
fMXWsOAtaLSF3953wf6Vmt6USttAGycwelrD0SE/FSWn3Usi9MHTo5xK3HqRh+8i
reKOAnMgiYcccWj0bbDyf1sups2/Ql8O/K/4aJreu/hLn7MR3x2p27/t0vld3VQ2
4AlGunpRPEM=
=DNgv
-----END PGP SIGNATURE-----
