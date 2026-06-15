#!/bin/bash
# CGNI VPS bootstrap — Ubuntu 26.04
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

echo "==> Directories"
mkdir -p /opt/cgni/{repo,coin-core,pool,explorer,bin}
mkdir -p /var/lib/cgni/{testnet,mainnet}
mkdir -p /var/log/cgni

echo "==> System packages"
apt-get update -qq
apt-get install -y -qq \
  build-essential cmake pkg-config ccache git curl wget \
  libboost-all-dev libssl-dev libzmq3-dev libunbound-dev \
  libsodium-dev libreadline-dev libldns-dev libexpat1-dev \
  libpgm-dev libhidapi-dev libusb-1.0-0-dev \
  libprotobuf-dev protobuf-compiler libgtest-dev \
  ufw screen htop jq python3

echo "==> Firewall"
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp comment SSH
ufw allow 19777/tcp comment CGNI-P2P-mainnet
ufw allow 29777/tcp comment CGNI-P2P-testnet
ufw allow 3333/tcp comment CGNI-pool-stratum
ufw allow 80/tcp comment HTTP-letsencrypt
ufw allow 443/tcp comment HTTPS
ufw allow 8080/tcp comment CGNI-pool-local
# RPC 19778 intentionally NOT exposed
echo "y" | ufw enable
ufw status verbose

echo "==> sysctl (optional tuning)"
cat >/etc/sysctl.d/99-cgni.conf <<'EOF'
vm.swappiness=10
net.core.somaxconn=4096
EOF
sysctl -p /etc/sysctl.d/99-cgni.conf || true

echo "==> Done bootstrap"
df -h /
free -h
