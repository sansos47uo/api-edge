FROM alpine:3.20

RUN apk add --no-cache nginx wget unzip bash curl gettext tar

# دانلود و استخراج پنل 3x-ui (هسته Xray داخل همین پوشه هست)
RUN wget -qO /tmp/ui.tar.gz https://github.com/MHSanaei/3x-ui/releases/latest/download/x-ui-linux-amd64.tar.gz \
    && tar -xzf /tmp/ui.tar.gz -C /usr/local/ \
    && mv /usr/local/x-ui/x-ui /usr/local/x-ui/control-panel \
    && chmod +x /usr/local/x-ui/control-panel \
    && rm -rf /tmp/ui.tar.gz

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY start.sh /start.sh

# اصلاح خودکار فرمت ویندوزی (CRLF) به لینوکسی (LF)
RUN sed -i 's/\r$//' /start.sh && chmod +x /start.sh

EXPOSE 3000
CMD ["/start.sh"]
