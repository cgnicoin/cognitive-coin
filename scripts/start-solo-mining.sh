#!/bin/bash
set -euo pipefail
ADDR="${CGNI_MINER_ADDRESS:?set CGNI_MINER_ADDRESS}"
PASS="${CGNI_WALLET_PASS:-cgni-testnet-2026}"

if ! pgrep -f cgni-wallet-rpc >/dev/null; then
  /opt/cgni/bin/cgni-wallet-rpc --testnet \
    --daemon-address 127.0.0.1:29778 \
    --wallet-file /var/lib/cgni/wallet/pool-wallet \
    --password "$PASS" \
    --rpc-bind-port 29779 --rpc-bind-ip 127.0.0.1 \
    --disable-rpc-ban \
    --log-file /var/log/cgni/pool-wallet-rpc.log --detach
  sleep 2
fi

curl -s -X POST http://127.0.0.1:29778/json_rpc \
  -H 'Content-Type: application/json' \
  -d "{\"jsonrpc\":\"2.0\",\"id\":\"0\",\"method\":\"start_mining\",\"params\":{\"miner_address\":\"$ADDR\",\"threads_count\":2,\"do_background_mining\":true,\"ignore_battery\":true}}"

echo
curl -s http://127.0.0.1:29778/get_info | python3 -c "import sys,json; d=json.load(sys.stdin); print('height',d.get('height'),'mining',d.get('busy_syncing'))"
