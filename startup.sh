#!/bin/bash
set -euxo pipefail

exec > /var/log/startup-script.log 2>&1

APP_DIR="/opt/wellness-demo1"
APP_PORT="${app_port}"

export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y curl git build-essential nginx

# เพิ่ม swap
fallocate -l 2G /swapfile || dd if=/dev/zero of=/swapfile bs=1M count=2048
chmod 600 /swapfile
mkswap /swapfile || true
swapon /swapfile || true

curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs

PUBLIC_IP=$(curl -s -H "Metadata-Flavor: Google" \
  http://metadata.google.internal/computeMetadata/v1/instance/network-interfaces/0/access-configs/0/external-ip)

NEXT_PUBLIC_APP_URL="http://$PUBLIC_IP"

mkdir -p /opt
rm -rf "$APP_DIR"
git clone "${web_repo_url}" "$APP_DIR"

cd "$APP_DIR"

cat > .env <<EOF
DATABASE_URL="${database_url}"
JWT_SECRET="${jwt_secret}"
PASSWORD_SALT="${password_salt}"
MONGODB_URI="${mongodb_uri}"
NEXT_PUBLIC_APP_URL="$NEXT_PUBLIC_APP_URL"
NODE_ENV="production"
PORT="${app_port}"
HOSTNAME="0.0.0.0"
EOF

rm -rf node_modules .next

if [ -f package-lock.json ]; then
  npm ci || npm install
else
  npm install
fi

npx prisma generate || true
npx prisma migrate deploy || true

cat > /etc/systemd/system/wellness-demo1.service <<EOF
[Unit]
Description=Wellness Demo 1 Next.js App
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/wellness-demo1
Environment=NODE_ENV=development
ExecStart=/usr/bin/env PORT=${app_port} HOSTNAME=0.0.0.0 npm run dev -- --hostname 0.0.0.0 --port ${app_port}
Restart=always
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable wellness-demo1
systemctl restart wellness-demo1

cat > /etc/nginx/sites-available/default <<EOF
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    server_name _;

    location / {
        proxy_pass http://127.0.0.1:${app_port};
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }
}
EOF

nginx -t
systemctl enable nginx
systemctl restart nginx

echo "===== DEPLOY COMPLETE ====="
echo "APP URL: http://$PUBLIC_IP"
systemctl status wellness-demo1 --no-pager || true
