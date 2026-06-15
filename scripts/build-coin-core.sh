#!/bin/bash
set -euo pipefail
cd /opt/cgni/coin-core
python3 /opt/cgni/scripts/patch-cgni.py
mkdir -p build /opt/cgni/bin
cd build
cmake .. -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTS=OFF
make -j4 daemon simplewallet wallet_rpc_server
BIN_DIR="$(pwd)/bin"
install -m 755 "$BIN_DIR/monerod" /opt/cgni/bin/cgnid
install -m 755 "$BIN_DIR/monero-wallet-cli" /opt/cgni/bin/cgni-wallet-cli
install -m 755 "$BIN_DIR/monero-wallet-rpc" /opt/cgni/bin/cgni-wallet-rpc
echo BUILD_OK
/opt/cgni/bin/cgnid --version
