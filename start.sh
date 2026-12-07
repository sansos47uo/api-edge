#!/bin/sh

UUID="${SERVICE_TOKEN:-$(cat /proc/sys/kernel/random/uuid)}"
WS_PATH="/cdn-$(echo "$UUID" | cut -c1-6)"

cd /app

# تنظیم پنل
./x-ui setting -port 2053 -webBasePath /managepanel/ || true

# ساخت کانفیگ nginx
export WS_PATH
envsubst '${WS_PATH}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# تست کانفیگ nginx (اگه خطا داشته باشه تو لاگ رِیلوی نشون می‌ده)
nginx -t

# اجرای پنل در پس‌زمینه
./x-ui &

# اجرای nginx در فرانت‌گراند (اگه کرش کنه، رِیلوی دلیلش رو نشون می‌ده)
nginx -g "daemon off;"
