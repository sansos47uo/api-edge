#!/bin/sh

UUID="${SERVICE_TOKEN:-$(cat /proc/sys/kernel/random/uuid)}"
WS_PATH="/cdn-$(echo "$UUID" | cut -c1-6)"

# رفتن به پوشه app تا پنل پوشه bin رو پیدا کنه
cd /app

# تنظیم پنل
./x-ui setting -port 2053 -webBasePath /managepanel/ || true

# ساخت کانفیگ nginx
export PORT="${PORT:-3000}"
export WS_PATH
envsubst '${PORT} ${WS_PATH}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# اجرای پنل
./x-ui &
PANEL_PID=$!

# اجرای nginx
nginx -g "daemon off;" &
NGINX_PID=$!

wait $NGINX_PID
kill $PANEL_PID 2>/dev/null || true
