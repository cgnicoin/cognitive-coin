#!/bin/bash
# CGNI testnet node (systemd-less, screen-friendly)
set -euo pipefail
BIN=/opt/cgni/bin/cgnid
DATA=/var/lib/cgni/testnet
LOG=/var/log/cgni/cgnid-testnet.log
MINER="${CGNI_MINER_ADDRESS:-}"
SEED_NODE="${CGNI_SEED_NODE:-127.0.0.1:29777}"
THREADS="${CGNI_MINING_THREADS:-2}"
mkdir -p "$DATA" /var/log/cgni

if pgrep -f "cgnid.*testnet" >/dev/null; then
  echo "cgnid testnet already running"
  exit 0
fi

ARGS=(
  --testnet
  --data-dir "$DATA"
  --log-file "$LOG"
  --log-level 1
  --p2p-bind-ip 0.0.0.0
  --p2p-bind-port 29777
  --rpc-bind-ip 127.0.0.1
  --rpc-bind-port 29778
  --confirm-external-bind
  --add-exclusive-node "$SEED_NODE"
  --no-sync
)

if [ -n "$MINER" ]; then
  ARGS+=(--start-mining "$MINER" --mining-threads "$THREADS")
fi

"$BIN" "${ARGS[@]}" --detach

sleep 3
echo "Node started. Log: $LOG"
tail -8 "$LOG" || true
