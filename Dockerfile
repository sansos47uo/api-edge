FROM alpine:3.20

# نصب پیش‌نیازها
RUN apk add --no-cache nginx wget unzip bash curl gettext tar

# دانلود نسخه 3.7.0 و استخراج در پوشه app
RUN wget -qO /tmp/ui.tar.gz https://github.com/MHSanaei/3x-ui/releases/download/v3.7.0/x-ui-linux-amd64.tar.gz \
    && mkdir -p /app \
    && tar -xzf /tmp/ui.tar.gz -C /tmp \
    && mv /tmp/x-ui/* /app/ \
    && rm -rf /tmp/ui.tar.gz /tmp/x-ui

# تنظیم پوشه کاری
WORKDIR /app

# کپی فایل‌های کانفیگ
COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY start.sh /start.sh

# اصلاح فرمت ویندوزی و اجرایی کردن
RUN sed -i 's/\r$//' /start.sh && chmod +x /start.sh

EXPOSE 3000
CMD ["/start.sh"]
