#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="${ROOT_DIR}/Sources"
DIST_DIR="${ROOT_DIR}/dist"
OUT_DYLIB="${DIST_DIR}/LCAnimeTheme.dylib"

mkdir -p "${DIST_DIR}"

echo "[*] Compiling LCAnimeTheme Apple Frosted Glass v6 (arm64, iOS 15.0+)..."
xcrun -sdk iphoneos clang \
  -shared \
  -fobjc-arc \
  -arch arm64 \
  -miphoneos-version-min=15.0 \
  -install_name "@rpath/LCAnimeTheme.dylib" \
  -I"${SRC_DIR}" \
  -framework UIKit \
  -framework Foundation \
  -framework QuartzCore \
  -framework PhotosUI \
  -framework ImageIO \
  -framework UniformTypeIdentifiers \
    -framework CoreGraphics \
  "${SRC_DIR}/LCATHostBridge.m" \
  "${SRC_DIR}/LCATWallpaperCanvasView.m" \
  "${SRC_DIR}/LCATThemeSheetController.m" \
  "${SRC_DIR}/LCATAppDesktopOverlay.m" \
  "${SRC_DIR}/LCATPluginEntry.m" \
  -o "${OUT_DYLIB}"

if command -v ldid >/dev/null 2>&1; then
  echo "[*] Signing with ldid..."
  ldid -S "${OUT_DYLIB}"
elif command -v codesign >/dev/null 2>&1; then
  echo "[*] Ad-hoc signing with codesign..."
  codesign -f -s - "${OUT_DYLIB}"
fi

echo "[+] Built successfully: ${OUT_DYLIB}"
file "${OUT_DYLIB}"
