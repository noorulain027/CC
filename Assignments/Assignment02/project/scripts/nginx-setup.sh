#!/usr/bin/env bash
set -euo pipefail

dnf upgrade -y
dnf install -y nginx openssl

install -d -m 0700 /etc/ssl/private
mkdir -p /etc/ssl/certs

mkdir -p /usr/share/nginx/html/errors

cat > /usr/share/nginx/html/errors/404.html <<'HTML'
<h1>404 - Page Not Found</h1>
<p>The requested resource could not be found.</p>
HTML

cat > /usr/share/nginx/html/errors/429.html <<'HTML'
<h1>429 - Too Many Requests</h1>
<p>Please slow down and try again later.</p>
HTML

cat > /usr/share/nginx/html/errors/502.html <<'HTML'
<h1>502 - Bad Gateway</h1>
<p>Backend servers are temporarily unavailable.</p>
HTML
install -d -o nginx -g nginx -m 0750 /var/cache/nginx

imds=http://169.254.169.254
token=$(curl -fsS --retry 4 --max-time 5 -X PUT "$imds/latest/api/token" \
  -H 'X-aws-ec2-metadata-token-ttl-seconds: 300')

public_ip=$(curl -fsS --max-time 5 -H "X-aws-ec2-metadata-token: $token" \
  "$imds/latest/meta-data/public-ipv4")

(
  umask 077
  openssl req -x509 -newkey rsa:2048 -sha256 -noenc -days 365 \
    -keyout /etc/ssl/private/selfsigned.key \
    -out /etc/ssl/certs/selfsigned.crt \
    -subj "/CN=$public_ip" \
    -addext "subjectAltName=IP:$public_ip" \
    -addext 'basicConstraints=CA:FALSE' \
    -addext 'keyUsage=digitalSignature,keyEncipherment' \
    -addext 'extendedKeyUsage=serverAuth'
)

chmod 0644 /etc/ssl/certs/selfsigned.crt

if [[ ! -e /etc/nginx/nginx.conf.bak ]]; then
  cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.bak
fi

cat > /etc/nginx/nginx.conf <<'NGINX'
user nginx;
worker_processes auto;
pid /run/nginx.pid;
error_log /var/log/nginx/error.log notice;

events {
    worker_connections 1024;
}

http {
    # Limit each client to 10 requests per second.
    limit_req_zone $binary_remote_addr zone=per_ip:10m rate=10r/s;
    limit_req_status 429;

    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    log_format main '$remote_addr "$request" $status '
                    'Upstream: $upstream_addr Cache: $upstream_cache_status';
    access_log /var/log/nginx/access.log main;

    proxy_cache_path /var/cache/nginx levels=1:2 keys_zone=my_cache:10m
                     max_size=1g inactive=60m use_temp_path=off;

    upstream backend_servers {
        zone backends 64k;
        %{ for ip in backend_private_ips ~}
        server ${ip}:80 max_fails=1 fail_timeout=10s%{ if ip == backend_private_ips[2] } backup%{ endif };
        %{ endfor ~}
    }

    server {
        listen 443 ssl;
        server_name _;

        ssl_certificate /etc/ssl/certs/selfsigned.crt;
        ssl_certificate_key /etc/ssl/private/selfsigned.key;
        ssl_protocols TLSv1.2 TLSv1.3;

        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header Referrer-Policy "no-referrer" always;
        add_header X-Cache-Status $upstream_cache_status always;

        error_page 404 /errors/404.html;
        error_page 429 /errors/429.html;
        error_page 502 503 504 /errors/502.html;

        location = /errors/404.html {
            root /usr/share/nginx/html;
            internal;
        }

        location = /errors/429.html {
            root /usr/share/nginx/html;
            internal;
        }

        location = /errors/502.html {
            root /usr/share/nginx/html;
            internal;
        }

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 2s;
        proxy_read_timeout 10s;
        proxy_next_upstream error timeout http_502 http_503 http_504;
        proxy_next_upstream_tries 3;

        location / {
            limit_req zone=per_ip burst=20 nodelay;
            proxy_pass http://backend_servers;
            proxy_cache my_cache;
            proxy_cache_key "$scheme$host$request_uri";
            proxy_cache_valid 200 60m;
        }

        location = /backend-check {
            proxy_cache off;
            proxy_pass http://backend_servers/;
        }

        location = /health {
            default_type text/plain;
            return 200 "Nginx is healthy\n";
        }
    }

    server {
        listen 80;
        server_name _;

        location = /health {
            default_type text/plain;
            return 200 "Nginx is healthy\n";
        }

        location / {
            return 301 https://$host$request_uri;
        }
    }
}
NGINX


# Install automated backend health monitoring.
cat > /usr/local/bin/backend-health-check.sh <<'HEALTHCHECK'
${backend_health_check_script}
HEALTHCHECK

chmod 0755 /usr/local/bin/backend-health-check.sh

cat > /etc/systemd/system/backend-health-check.service <<'SERVICE'
[Unit]
Description=Check Apache backend server health

[Service]
Type=oneshot
ExecStart=/usr/local/bin/backend-health-check.sh
SERVICE

cat > /etc/systemd/system/backend-health-check.timer <<'TIMER'
[Unit]
Description=Run backend health checks every minute

[Timer]
OnBootSec=1min
OnUnitActiveSec=1min
Unit=backend-health-check.service

[Install]
WantedBy=timers.target
TIMER

systemctl daemon-reload
systemctl enable --now backend-health-check.timer

nginx -t
systemctl enable --now nginx
systemctl reload nginx
