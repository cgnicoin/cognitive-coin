#!/bin/bash
set -euo pipefail
cd /opt/cgni/coin-core/build
if [ ! -f bin/monero-wallet-cli ]; then
  make -j4 simplewallet wallet_rpc_server
fi
install -m 755 bin/monero-wallet-cli /opt/cgni/bin/cgni-wallet-cli
install -m 755 bin/monero-wallet-rpc /opt/cgni/bin/cgni-wallet-rpc
echo WALLET_BUILD_OK
/opt/cgni/bin/cgni-wallet-cli --version
