#!/usr/bin/env bash
# Fetch Office Oxide's prebuilt desktop shared libraries for the FFI plugin.
#
# Downloads the upstream release's native-<os>-<arch> archives and writes:
#   macos/Libraries/liboffice_oxide.dylib          universal arm64 + x86_64,
#                                                  id @rpath/liboffice_oxide.dylib,
#                                                  ad-hoc signed
#   native/linux/{x64,arm64}/lib/liboffice_oxide.so
#   native/windows/{x64,arm64}/lib/office_oxide.dll
#
# Usage:
#   ./packages/office_viewer_engine_convert/tool/fetch_desktop_oxide.sh
#   OFFICE_OXIDE_TAG=v0.1.2 ./packages/office_viewer_engine_convert/tool/fetch_desktop_oxide.sh
#
# Requires: curl, tar, unzip; on macOS also lipo, install_name_tool, codesign
# (Xcode command line tools). Run it on macOS to refresh the macOS library.
set -euo pipefail

TAG="${OFFICE_OXIDE_TAG:-v0.1.2}"
BASE="https://github.com/yfedoseev/office_oxide/releases/download/$TAG"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PKG_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "==> Tag:     $TAG"
echo "==> Package: $PKG_ROOT"

fetch() { curl -sSfL -o "$WORK/$1" "$BASE/$1"; }

# Linux
for pair in x86_64:x64 aarch64:arm64; do
  up="${pair%%:*}"; arch="${pair##*:}"
  fetch "native-linux-$up.tar.gz"
  mkdir -p "$WORK/linux-$arch" "$PKG_ROOT/native/linux/$arch/lib"
  tar xzf "$WORK/native-linux-$up.tar.gz" -C "$WORK/linux-$arch" ./lib/liboffice_oxide.so
  install -m 755 "$WORK/linux-$arch/lib/liboffice_oxide.so" "$PKG_ROOT/native/linux/$arch/lib/liboffice_oxide.so"
done

# Windows
for pair in x86_64:x64 aarch64:arm64; do
  up="${pair%%:*}"; arch="${pair##*:}"
  fetch "native-windows-$up.zip"
  mkdir -p "$PKG_ROOT/native/windows/$arch/lib"
  unzip -oqj "$WORK/native-windows-$up.zip" lib/office_oxide.dll -d "$WORK/windows-$arch"
  install -m 644 "$WORK/windows-$arch/office_oxide.dll" "$PKG_ROOT/native/windows/$arch/lib/office_oxide.dll"
done

# macOS (universal)
if [[ "$(uname)" == "Darwin" ]]; then
  for up in aarch64 x86_64; do
    fetch "native-macos-$up.tar.gz"
    mkdir -p "$WORK/macos-$up"
    tar xzf "$WORK/native-macos-$up.tar.gz" -C "$WORK/macos-$up" ./lib/liboffice_oxide.dylib
  done
  out="$PKG_ROOT/macos/Libraries/liboffice_oxide.dylib"
  mkdir -p "$(dirname "$out")"
  lipo -create "$WORK/macos-aarch64/lib/liboffice_oxide.dylib" \
    "$WORK/macos-x86_64/lib/liboffice_oxide.dylib" -output "$out"
  install_name_tool -id @rpath/liboffice_oxide.dylib "$out" 2>/dev/null
  codesign -f -s - "$out"
  # Not downloaded through a browser, but clear the flag anyway so
  # Gatekeeper never blocks dlopen during `flutter test`.
  xattr -d com.apple.quarantine "$out" 2>/dev/null || true
else
  echo "==> Skipping macOS (needs lipo/codesign; run on macOS)"
fi

echo "==> Done. SHA-256:"
cd "$PKG_ROOT"
shasum -a 256 macos/Libraries/liboffice_oxide.dylib native/*/*/lib/* 2>/dev/null || true
