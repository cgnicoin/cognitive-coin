#!/bin/bash
# Deploy wallet page + nginx routes
set -euo pipefail
WEB=/var/www/cgnicoin
mkdir -p "$WEB/wallet"
cp -r /opt/cgni/web/wallet/* "$WEB/wallet/" 2>/dev/null || cp /opt/cgni/repo/web/wallet/index.html "$WEB/wallet/"

cat > /etc/nginx/sites-available/cgnicoin <<'EOF'
server {
    listen 443 ssl;
    listen [::]:443 ssl;
    server_name cgnicoin.com www.cgnicoin.com;

    ssl_certificate /etc/letsencrypt/live/cgnicoin.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/cgnicoin.com/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;

    location /wallet {
        alias /var/www/cgnicoin/wallet/;
        index index.html;
    }

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}

server {
    listen 80;
    listen [::]:80;
    server_name cgnicoin.com www.cgnicoin.com;
    return 301 https://$host$request_uri;
}
EOF

nginx -t && systemctl reload nginx
echo "WALLET_SITE_OK https://cgnicoin.com/wallet"
