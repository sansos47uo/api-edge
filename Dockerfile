FROM alpine:3.20

RUN apk add --no-cache nginx wget unzip bash curl gettext tar

# دانلود و استخراج پنل در پوشه app
RUN wget -qO /tmp/ui.tar.gz https://github.com/MHSanaei/3x-ui/releases/latest/download/x-ui-linux-amd64.tar.gz \
    && mkdir -p /app \
    && tar -xzf /tmp/ui.tar.gz -C /tmp \
    && mv /tmp/x-ui/* /app/ \
    && rm -rf /tmp/ui.tar.gz /tmp/x-ui

# تنظیم پوشه کاری روی app
WORKDIR /app

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY start.sh /start.sh

# اصلاح اینترهای ویندوزی و اجرایی کردن
RUN sed -i 's/\r$//' /start.sh && chmod +x /start.sh

EXPOSE 3000
CMD ["/start.sh"]
