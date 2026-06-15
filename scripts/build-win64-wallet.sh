#!/bin/bash
# Cross-build cgni-wallet-cli for Windows x64 (runs on VPS, ~1-3 hours)
set -euo pipefail
LOG=/var/log/cgni/build-win64.log
exec > >(tee -a "$LOG") 2>&1
echo "=== build-win64-wallet $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="

cd /opt/cgni/coin-core
python3 /opt/cgni/scripts/patch-cgni.py

apt-get install -y -qq mingw-w64 nsis zip 2>/dev/null || true

HOST=x86_64-w64-mingw32
DEPS=/opt/cgni/coin-core/contrib/depends

if [ ! -d "$DEPS/$HOST" ]; then
  echo "Building depends for $HOST (long step)..."
  make -C "$DEPS" HOST=$HOST -j4
fi

BUILD=/opt/cgni/coin-core/build-win64
rm -rf "$BUILD"
mkdir -p "$BUILD"
cd "$BUILD"

cmake .. \
  -DCMAKE_TOOLCHAIN_FILE="../contrib/depends/$HOST/share/toolchain.cmake" \
  -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_TESTS=OFF \
  -DBUILD_DAEMON=OFF \
  -DBUILD_GUI=OFF

make -j4 simplewallet
install -m 755 bin/monero-wallet-cli.exe /opt/cgni/bin/cgni-wallet-cli.exe

# Package for release
PKG=/tmp/cgni-wallet-win64
rm -rf "$PKG" /tmp/cgni-wallet-win64.zip
mkdir -p "$PKG"
cp /opt/cgni/bin/cgni-wallet-cli.exe "$PKG/"
cp /opt/cgni/wallet/windows/create-wallet.bat "$PKG/" 2>/dev/null || true
cp /opt/cgni/wallet/windows/show-address.bat "$PKG/" 2>/dev/null || true
cp /opt/cgni/wallet/windows/README.txt "$PKG/" 2>/dev/null || true
cd "$PKG" && zip -r /tmp/cgni-wallet-win64.zip .
echo "WIN64_OK /tmp/cgni-wallet-win64.zip $(ls -lh /tmp/cgni-wallet-win64.zip)"
