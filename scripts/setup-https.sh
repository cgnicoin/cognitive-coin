#!/bin/bash
# HTTPS for cgnicoin.com → pool web UI (localhost:8080)
set -euo pipefail

DOMAIN="${CGNI_DOMAIN:-cgnicoin.com}"
EMAIL="${CGNI_LETSENCRYPT_EMAIL:-admin@${DOMAIN}}"

apt-get update -qq
apt-get install -y -qq nginx certbot python3-certbot-nginx

ufw allow 80/tcp 2>/dev/null || true
ufw allow 443/tcp 2>/dev/null || true

cat > /etc/nginx/sites-available/cgnicoin <<EOF
server {
    listen 80;
    listen [::]:80;
    server_name ${DOMAIN} www.${DOMAIN};

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

ln -sf /etc/nginx/sites-available/cgnicoin /etc/nginx/sites-enabled/cgnicoin
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable nginx
systemctl reload nginx

if certbot certificates 2>/dev/null | grep -q "${DOMAIN}"; then
  certbot renew --quiet || true
else
  certbot --nginx -d "${DOMAIN}" -d "www.${DOMAIN}" \
    --non-interactive --agree-tos -m "${EMAIL}" --redirect
fi

systemctl reload nginx
echo "HTTPS_OK https://${DOMAIN}/"
