#!/bin/bash
set -e

# شبیه‌سازی متغیرهای محیطی
export NGINX_PORT=${PORT:-3000}
export AUTH_PORT=10053
export WS_PORT=10081
export XHTTP_PORT=10082

# مسیرهای استتار شده (اسلش آخر مسیر API اصلاح شد)
export API_PATH="/api/v1/auth/"
export WS_PATH="/socket.io"
export XHTTP_PATH="/rpc"

export APP_HOME=/var/lib/auth-service
export APP_DB_DIR=/etc/auth-service

if [ -f "${APP_DB_DIR}/x-ui.db" ] && [ ! -f "${APP_DB_DIR}/auth.db" ]; then
    mv "${APP_DB_DIR}/x-ui.db" "${APP_DB_DIR}/auth.db"
fi

cd ${APP_HOME}

./auth-service setting -port ${AUTH_PORT} -webBasePath "${API_PATH}" || true

envsubst '${NGINX_PORT} ${AUTH_PORT} ${WS_PORT} ${XHTTP_PORT} ${API_PATH} ${WS_PATH} ${XHTTP_PATH}' \
    < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

./auth-service &

sleep 3

nginx -t
exec nginx -g "daemon off;"
