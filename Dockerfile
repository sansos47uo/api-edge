FROM alpine:3.20

RUN apk add --no-cache nginx wget unzip bash curl gettext

# دانلود Xray
RUN wget -qO /tmp/core.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip \
    && unzip -q /tmp/core.zip -d /tmp/core \
    && mv /tmp/core/xray /usr/local/bin/gateway-core \
    && chmod +x /usr/local/bin/gateway-core \
    && rm -rf /tmp/core /tmp/core.zip

# دانلود پنل
RUN wget -qO /tmp/ui.tar.gz https://github.com/MHSanaei/3x-ui/releases/latest/download/x-ui-linux-amd64.tar.gz \
    && mkdir -p /etc/x-ui \
    && tar -xzf /tmp/ui.tar.gz -C /tmp \
    && mv /tmp/x-ui/x-ui /usr/local/bin/control-panel \
    && mv /tmp/x-ui/bin /usr/local/bin/panel-bin \
    && chmod +x /usr/local/bin/control-panel \
    && rm -rf /tmp/ui.tar.gz /tmp/x-ui

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 3000
CMD ["/start.sh"]