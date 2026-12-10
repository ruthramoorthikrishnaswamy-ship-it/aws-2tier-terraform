#!/bin/bash
set -euxo pipefail

dnf install -y python3-pip
mkdir -p /opt/app

cat > /opt/app/app.py <<'PYEOF'
${app_code}
PYEOF

pip3 install flask pymysql boto3 gunicorn

cat > /etc/systemd/system/webapp.service <<EOF
[Unit]
Description=Two-tier demo web app
After=network-online.target

[Service]
WorkingDirectory=/opt/app
Environment=DB_HOST=${db_host}
Environment=DB_NAME=${db_name}
Environment=DB_SECRET_ARN=${db_secret_arn}
Environment=AWS_DEFAULT_REGION=${region}
ExecStart=/usr/local/bin/gunicorn --bind 0.0.0.0:${app_port} --workers 2 app:app
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now webapp
