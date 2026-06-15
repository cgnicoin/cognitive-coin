#!/bin/bash
set -euo pipefail
POOL_DIR=/opt/cgni/pool
WALLET_DIR=/var/lib/cgni/wallet
PASS="${CGNI_WALLET_PASS:-cgni-testnet-2026}"
CONF=/opt/cgni/pool/config/pool-testnet.conf
MONERO_ROOT=/opt/cgni/coin-core

apt-get install -y -qq liblmdb-dev libevent-dev libjson-c-dev uuid-dev 2>/dev/null || true

# Pool wallet address
POOL_ADDR=$(/opt/cgni/bin/cgni-wallet-cli --testnet \
  --wallet-file "$WALLET_DIR/pool-wallet" --password "$PASS" \
  --daemon-address 127.0.0.1:29778 --command address 2>/dev/null | grep -oE 'cm4[a-zA-Z0-9]{95,}' | head -1)

mkdir -p /opt/cgni/pool/config /var/lib/cgni/pool
sed "s|POOL_WALLET_ADDRESS|$POOL_ADDR|" \
  /opt/cgni/scripts/pool-testnet.conf.template > "$CONF" 2>/dev/null || true

if [ ! -f "$CONF" ]; then
  mkdir -p /opt/cgni/pool/config
  cat > "$CONF" <<EOF
pool-listen = 0.0.0.0
pool-port = 3333
webui-listen = 0.0.0.0
webui-port = 8080
rpc-host = 127.0.0.1
rpc-port = 29778
wallet-rpc-host = 127.0.0.1
wallet-rpc-port = 29779
pool-wallet = $POOL_ADDR
pool-fee = 0.01
payment-threshold = 0.01
log-level = 3
log-file = /var/log/cgni/pool.log
data-dir = /var/lib/cgni/pool
forked = 1
pool-start-diff = 1000
EOF
fi

export MONERO_ROOT
export MONERO_BUILD_ROOT="${MONERO_BUILD_ROOT:-$MONERO_ROOT/build/Linux/release-v0.18/release}"

# Boost >=1.69: boost_system is header-only, no .so on Ubuntu 26
if grep -q 'boost_system' "$POOL_DIR/Makefile"; then
  sed -i 's/ boost_system-mt//g; s/ boost_system//g' "$POOL_DIR/Makefile"
fi

cd "$POOL_DIR"
make clean 2>/dev/null || true
make release 2>&1 | tee /var/log/cgni/pool-build.log | tail -30

if [ -f build/release/monero-pool ]; then
  install -m 755 build/release/monero-pool /opt/cgni/bin/cgni-pool
elif [ -f build/monero-pool ]; then
  install -m 755 build/monero-pool /opt/cgni/bin/cgni-pool
fi

echo "POOL_BUILD_OK pool-wallet=$POOL_ADDR"
