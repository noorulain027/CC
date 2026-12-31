#!/usr/bin/env bash
set -u

LOG_FILE="/var/log/nginx/backend-health.log"
NGINX_CONFIG="/etc/nginx/nginx.conf"

timestamp=$(date '+%Y-%m-%d %H:%M:%S')

while read -r ip; do
    [ -z "$ip" ] && continue

    if curl -fsS --connect-timeout 2 --max-time 3 \
        "http://${ip}/" -o /dev/null; then
        echo "$timestamp | $ip | HEALTHY" >> "$LOG_FILE"
    else
        echo "$timestamp | $ip | UNHEALTHY" >> "$LOG_FILE"
    fi
done < <(
    awk '
    /upstream backend_servers/ { inside=1; next }
    inside && /}/ { inside=0 }
    inside && /server [0-9.]+:80/ {
        for (i=1; i<=NF; i++)
            if ($i ~ /^[0-9.]+:80$/) {
                sub(/:80$/, "", $i)
                print $i
            }
    }' "$NGINX_CONFIG"
)
