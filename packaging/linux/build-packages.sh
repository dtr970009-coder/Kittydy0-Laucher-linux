#!/bin/bash
# Dùng: build-packages.sh <amd64|arm64> <thư-mục-publish> <phiên-bản>
# Tạo kittydy0-launcher_<ver>_<arch>.deb và KittyDy0Launcher-<ver>-<arch>.AppImage
set -euo pipefail
ARCH="$1"; PUB="$(readlink -f "$2")"; VER="$3"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
ICON="${ICON:-$ROOT/src/KittyDy0Launcher/Assets/icon.png}"
OUT="$ROOT/dist"; mkdir -p "$OUT"
case "$ARCH" in amd64) AI_ARCH=x86_64;; arm64) AI_ARCH=aarch64;; *) echo "arch sai"; exit 1;; esac

# ---------- .deb ----------
D="$(mktemp -d)/pkg"
mkdir -p "$D/DEBIAN" "$D/opt/kittydy0-launcher" "$D/usr/bin" \
         "$D/usr/share/applications" "$D/usr/share/icons/hicolor/256x256/apps"
cp "$PUB/kittydy0" "$D/opt/kittydy0-launcher/kittydy0"
cp "$HERE/kittydy0-launcher" "$D/opt/kittydy0-launcher/kittydy0-launcher"
chmod 755 "$D/opt/kittydy0-launcher/"*
ln -s /opt/kittydy0-launcher/kittydy0 "$D/usr/bin/kittydy0"
ln -s /opt/kittydy0-launcher/kittydy0-launcher "$D/usr/bin/kittydy0-launcher"
cp "$HERE/kittydy0-launcher.desktop" "$D/usr/share/applications/"
[ -f "$ICON" ] && cp "$ICON" "$D/usr/share/icons/hicolor/256x256/apps/kittydy0-launcher.png"
cat > "$D/DEBIAN/control" <<CTL
Package: kittydy0-launcher
Version: $VER
Section: games
Priority: optional
Architecture: $ARCH
Depends: libc6, zlib1g, libssl3 | libssl3t64 | libssl1.1
Recommends: xdg-utils
Maintainer: KittyDy0 Network <noreply@kittydy0.online>
Description: KittyDy0 Launcher - launcher Minecraft cua KittyDy0 Network
 Tu tai Java, quan ly nhieu instance, du moi phien ban Minecraft.
 Ban Linux hien la ban dong lenh (kittydy0 / kittydy0-launcher).
CTL
dpkg-deb --root-owner-group --build "$D" "$OUT/kittydy0-launcher_${VER}_${ARCH}.deb"

# ---------- AppImage ----------
A="$(mktemp -d)/KittyDy0.AppDir"
mkdir -p "$A/usr/bin"
cp "$PUB/kittydy0" "$A/usr/bin/kittydy0"
cp "$HERE/kittydy0-launcher" "$A/usr/bin/kittydy0-launcher"
chmod 755 "$A/usr/bin/"*
cp "$HERE/kittydy0-launcher.desktop" "$A/"
[ -f "$ICON" ] && cp "$ICON" "$A/kittydy0-launcher.png" && cp "$ICON" "$A/.DirIcon"
cat > "$A/AppRun" <<'RUN'
#!/bin/bash
HERE="$(dirname "$(readlink -f "$0")")"
export PATH="$HERE/usr/bin:$PATH"
if [ $# -gt 0 ]; then exec "$HERE/usr/bin/kittydy0" "$@"; fi
exec "$HERE/usr/bin/kittydy0-launcher"
RUN
chmod 755 "$A/AppRun"
TOOL="$(mktemp -d)/appimagetool"
curl -fsSL -o "$TOOL" "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage"
chmod +x "$TOOL"
ARCH=$AI_ARCH "$TOOL" --appimage-extract-and-run "$A" "$OUT/KittyDy0Launcher-${VER}-${AI_ARCH}.AppImage"
ls -lh "$OUT"
