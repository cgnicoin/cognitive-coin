#!/bin/bash
set -euo pipefail
WALLET_DIR=/var/lib/cgni/wallet
PASS="${CGNI_WALLET_PASS:-cgni-testnet-2026}"
CLI=/opt/cgni/bin/cgni-wallet-cli
mkdir -p "$WALLET_DIR" /var/log/cgni

make_wallet() {
  local name="$1"
  local file="$WALLET_DIR/$name"
  if [ -f "$file" ] && [ "${CGNI_FORCE_WALLET:-0}" != "1" ]; then
    echo "exists: $file"
    return 0
  fi
  rm -f "$file" "$file.keys" "$file.address.txt" 2>/dev/null || true
  "$CLI" --testnet \
    --daemon-address 127.0.0.1:29778 \
    --generate-new-wallet "$file" \
    --password "$PASS" \
    --mnemonic-language English \
    --restore-height 0 \
    --log-file "/var/log/cgni/wallet-${name}.log" \
    --command exit
}

make_wallet cgni-testnet
make_wallet pool-wallet

echo "=== MINER WALLET ADDRESS ==="
"$CLI" --testnet --wallet-file "$WALLET_DIR/cgni-testnet" --password "$PASS" \
  --daemon-address 127.0.0.1:29778 --command address

echo "=== POOL WALLET ADDRESS ==="
"$CLI" --testnet --wallet-file "$WALLET_DIR/pool-wallet" --password "$PASS" \
  --daemon-address 127.0.0.1:29778 --command address
