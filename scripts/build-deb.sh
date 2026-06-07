#!/usr/bin/env bash
# Build a .deb from the Makefile install layout. Output: build/*.deb
set -euo pipefail
cd "$(dirname "$0")/.."

PKG="battery-popup"
VERSION="$(cat VERSION)"
ARCH="all"
STAGE="build/${PKG}_${VERSION}_${ARCH}"

rm -rf "$STAGE"
make install DESTDIR="$STAGE" PREFIX=/usr >/dev/null

mkdir -p "$STAGE/DEBIAN"
cat > "$STAGE/DEBIAN/control" <<EOF
Package: $PKG
Version: $VERSION
Section: utils
Priority: optional
Architecture: $ARCH
Depends: xterm, systemd
Maintainer: Michael Newcombe <mikethetreeclimber@gmail.com>
Homepage: https://github.com/ArbmanX/battery-popup
Description: Flashing terminal battery-threshold alerts
 Pops up a colored xterm card when the battery crosses configurable charge
 thresholds (default 80/60/40/20/10%/5%) in either direction. Each card shows
 a gauge bar, severity colors and a live countdown; levels at or below 10%
 open a larger window with a flashing CRITICAL title. Runs as a per-user
 systemd timer that polls once a minute.
EOF

install -Dm755 packaging/postinst "$STAGE/DEBIAN/postinst"

OUT="build/${PKG}_${VERSION}_${ARCH}.deb"
dpkg-deb --build --root-owner-group "$STAGE" "$OUT"
echo "Built: $OUT"
