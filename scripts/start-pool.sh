#!/bin/bash
set -euo pipefail
PASS="${CGNI_WALLET_PASS:-cgni-testnet-2026}"
WALLET_DIR=/var/lib/cgni/wallet
CONF=/opt/cgni/pool/config/pool-testnet.conf

if ! pgrep -f "cgni-wallet-rpc" >/dev/null; then
  /opt/cgni/bin/cgni-wallet-rpc --testnet \
    --daemon-address 127.0.0.1:29778 \
    --wallet-file "$WALLET_DIR/pool-wallet" \
    --password "$PASS" \
    --rpc-bind-port 29779 \
    --rpc-bind-ip 127.0.0.1 \
    --disable-rpc-ban \
    --log-file /var/log/cgni/pool-wallet-rpc.log \
    --detach
  sleep 3
fi

if pgrep -f "cgni-pool" >/dev/null; then
  echo "pool already running"
  exit 0
fi

nohup /opt/cgni/bin/cgni-pool --config-file "$CONF" \
  --log-file /var/log/cgni/pool.log \
  --pid-file /var/run/cgni-pool.pid \
  >> /var/log/cgni/pool.log 2>&1 &
sleep 2
pgrep -af cgni-pool || { echo "pool failed to start"; exit 1; }
echo "Pool started on :3333, web UI :8080"
