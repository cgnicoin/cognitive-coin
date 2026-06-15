#!/bin/bash
# Wipe Monero-synced testnet data, re-patch CGNI genesis/network, rebuild, restart.
set -euo pipefail

LOG=/var/log/cgni/reset-testnet.log
exec > >(tee -a "$LOG") 2>&1
echo "=== reset-testnet-chain $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="

pkill -f cgni-pool || true
pkill -f cgni-wallet-rpc || true
pkill -f 'cgnid.*testnet' || true
sleep 2

echo "Wiping /var/lib/cgni/testnet ..."
rm -rf /var/lib/cgni/testnet
mkdir -p /var/lib/cgni/testnet

python3 /opt/cgni/scripts/patch-cgni.py

echo "Rebuilding coin-core (daemon + wallets) ..."
bash /opt/cgni/scripts/build-coin-core.sh

echo "Rebuilding monero release libs for pool ..."
cd /opt/cgni/coin-core
make release 2>&1 | tail -5

echo "Rebuilding pool ..."
bash /opt/cgni/scripts/setup-pool.sh

MINER=$(grep -oE 'cm4[a-zA-Z0-9]{95,}' /var/log/cgni/wallet-cgni-testnet.log 2>/dev/null | head -1 || true)
export CGNI_MINER_ADDRESS="${CGNI_MINER_ADDRESS:-$MINER}"

echo "Starting fresh CGNI testnet node (miner=${CGNI_MINER_ADDRESS:-none}) ..."
bash /opt/cgni/scripts/start-testnet-node.sh

sleep 5
curl -s http://127.0.0.1:29778/json_rpc -d '{"jsonrpc":"2.0","id":"0","method":"get_info"}' -H 'Content-Type: application/json' | head -c 500 || true
echo
echo "RESET_TESTNET_OK"
