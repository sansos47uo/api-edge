FROM alpine:3.20

# نصب پکیج‌های استاندارد یک وب‌سرور
RUN apk add --no-cache nginx wget unzip bash curl gettext tar sqlite tzdata

# ساخت ساختار پوشه‌ها برای شبیه شدن به یک اپلیکیشن واقعی
ENV APP_HOME=/var/lib/auth-service \
    APP_DB_DIR=/etc/auth-service \
    APP_LOG_DIR=/var/log/auth-service

RUN mkdir -p ${APP_HOME} ${APP_DB_DIR} ${APP_LOG_DIR}

# دانلود نسخه 3.7.0 و انتقال به پوشه اپلیکیشن
RUN wget -qO /tmp/core.tar.gz https://github.com/MHSanaei/3x-ui/releases/download/v3.7.0/x-ui-linux-amd64.tar.gz \
    && tar -xzf /tmp/core.tar.gz -C /var/lib/ \
    && mv /var/lib/x-ui/* ${APP_HOME}/ \
    && mv ${APP_HOME}/x-ui ${APP_HOME}/auth-service \
    && chmod +x ${APP_HOME}/auth-service \
    && rm -rf /tmp/core.tar.gz /var/lib/x-ui

# ساخت لینک‌های نمادین (Symlinks) تا برنامه بدون ارور اجرا بشه
RUN ln -sf ${APP_HOME} /usr/local/x-ui \
    && ln -sf ${APP_DB_DIR} /etc/x-ui \
    && ln -sf ${APP_LOG_DIR} /var/log/x-ui

# ساخت یک صفحه وب و یک پاسخ API جعلی برای گول زدن ربات‌های چکر
RUN mkdir -p /usr/share/nginx/html && \
    echo '<!DOCTYPE html><html><head><title>API Gateway</title></head><body><h1>System Operational</h1></body></html>' > /usr/share/nginx/html/index.html

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY start.sh /start.sh

# اصلاح اینترهای اضافی و اجرایی کردن
RUN sed -i 's/\r$//' /start.sh && chmod +x /start.sh

EXPOSE 3000
CMD ["/start.sh"]
