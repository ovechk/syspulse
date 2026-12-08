#!/bin/bash
set -e

echo "--- Building binary ---"
GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -o dist/syspulse .

echo "--- Packaging .deb ---"
PKG=syspulse
VER=$(grep -oP 'const Version = "\K[0-9.]+' main.go)

apt-get update && apt-get install -y dpkg

ROOT=build/${PKG}_${VER}
rm -rf build
mkdir -p ${ROOT}/DEBIAN ${ROOT}/usr/bin
cp dist/syspulse ${ROOT}/usr/bin/${PKG}
chmod 755 ${ROOT}/usr/bin/${PKG}

cat > ${ROOT}/DEBIAN/control <<EOF
Package: ${PKG}
Version: ${VER}
Section: utils
Priority: optional
Architecture: amd64
Maintainer: DevOps Team <devops@example.com>
Description: Lightweight CLI tool for a system health snapshot
 Reads /proc and reports uptime, load average and memory info.
Depends: libc6 (>= 2.17)
EOF

dpkg-deb --build --root-owner-group ${ROOT} dist/${PKG}_${VER}_amd64.deb
echo "✓ built dist/${PKG}_${VER}_amd64.deb"
