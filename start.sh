#!/bin/sh

UUID="${SERVICE_TOKEN:-$(cat /proc/sys/kernel/random/uuid)}"
WS_PATH="/cdn-$(echo "$UUID" | cut -c1-6)"

# تنظیم پورت و مسیر پنل
/usr/local/x-ui/control-panel setting -port 2053 -webBasePath /managepanel/ || true

# جایگزینی پورت و مسیر در کانفیگ nginx
export PORT="${PORT:-3000}"
export WS_PATH
envsubst '${PORT} ${WS_PATH}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# اجرای پنل (که خودش به طور خودکار Xray رو هم بالا میاره)
/usr/local/x-ui/control-panel &
PANEL_PID=$!

# اجرای nginx
nginx -g "daemon off;" &
NGINX_PID=$!

wait $NGINX_PID
kill $PANEL_PID 2>/dev/null || true
