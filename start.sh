#!/bin/bash
set -e

# شبیه‌سازی متغیرهای محیطی یک سرویس ابری معمولی
export NGINX_PORT=${PORT:-3000}
export AUTH_PORT=8080
export WS_PORT=8081
export XHTTP_PORT=8082

# مسیرهای استتار شده (شبیه به مسیرهای استاندارد API)
export API_PATH="/api/v1/auth"
export WS_PATH="/socket.io"
export XHTTP_PATH="/rpc"

export APP_HOME=/var/lib/auth-service
export APP_DB_DIR=/etc/auth-service

# تغییر نام دیتابیس برای مخفی کاری
if [ -f "${APP_DB_DIR}/x-ui.db" ] && [ ! -f "${APP_DB_DIR}/auth.db" ]; then
    mv "${APP_DB_DIR}/x-ui.db" "${APP_DB_DIR}/auth.db"
fi

cd ${APP_HOME}

# تنظیم پنل با اسم و مسیر جعلی
./auth-service setting -port ${AUTH_PORT} -webBasePath "${API_PATH}" || true

# ساختن کانفیگ nginx با متغیرها
envsubst '${NGINX_PORT} ${AUTH_PORT} ${WS_PORT} ${XHTTP_PORT} ${API_PATH} ${WS_PATH} ${XHTTP_PATH}' \
    < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# اجرای سرویس در پس‌زمینه
./auth-service &

# صبر برای بالا آمدن سرویس
sleep 3

nginx -t
# nginx در فرانت‌گراند می‌مونه تا رِیلوی فکر کنه این یه وب‌سرور معمولیه
exec nginx -g "daemon off;"
