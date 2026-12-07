#!/bin/sh

UUID="${SERVICE_TOKEN:-$(cat /proc/sys/kernel/random/uuid)}"
WS_PATH="/cdn-$(echo "$UUID" | cut -c1-6)"

cat > /tmp/gw.json <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [
    {
      "listen": "0.0.0.0",
      "port": 8080,
      "protocol": "vless",
      "settings": {
        "clients": [{"id": "${UUID}"}],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": {"path": "${WS_PATH}"}
      }
    },
    {
      "listen": "0.0.0.0",
      "port": 8443,
      "protocol": "vless",
      "settings": {
        "clients": [{"id": "${UUID}"}],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "xhttp",
        "security": "reality",
        "realitySettings": {
          "dest": "www.microsoft.com:443",
          "serverNames": ["www.microsoft.com"],
          "privateKey": "$( /usr/local/bin/gateway-core x25519 | grep -i private | awk '{print $2}' )",
          "shortIds": [""]
        },
        "xhttpSettings": {
          "mode": "stream-one",
          "path": "/xhttp"
        }
      }
    }
  ],
  "outbounds": [{"protocol": "freedom"}]
}
EOF

/usr/local/bin/control-panel setting -port 2053 -webBasePath /managepanel/ || true

export PORT="${PORT:-3000}"
export WS_PATH
envsubst '${PORT} ${WS_PATH}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

/usr/local/bin/gateway-core -c /tmp/gw.json &
CORE_PID=$!

/usr/local/bin/control-panel &
PANEL_PID=$!

nginx -g "daemon off;" &
NGINX_PID=$!

wait $NGINX_PID
kill $CORE_PID $PANEL_PID 2>/dev/null || true