FROM alpine:3.19

RUN sed -i 's/https/http/g' /etc/apk/repositories && \
    apk add --no-cache \
    php82 \
    php82-mysqli \
    php82-json \
    php82-ctype \
    php82-pdo \
    php82-pdo_mysql \
    php82-session \
    curl

RUN mkdir -p /var/www/html \
    && curl -fsSL https://www.adminer.org/latest.php -o /var/www/html/index.php

EXPOSE 8080

CMD ["php82", "-S", "0.0.0.0:8080", "-t", "/var/www/html"]
