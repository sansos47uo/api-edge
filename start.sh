#!/bin/sh

UUID="${SERVICE_TOKEN:-$(cat /proc/sys/kernel/random/uuid)}"
WS_PATH="/cdn-$(echo "$UUID" | cut -c1-6)"

cd /app

# ست کردن مسیر دیتابیس روی Volume
./x-ui setting -port 2053 -webBasePath /managepanel/ -dbPath /etc/x-ui/x-ui.db || true

# ساخت کانفیگ nginx
export WS_PATH
envsubst '${WS_PATH}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# تست کانفیگ nginx
nginx -t

# اجرای پنل
./x-ui &

# اجرای nginx
nginx -g "daemon off;"
