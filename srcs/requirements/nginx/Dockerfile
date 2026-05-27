FROM alpine:3.19

RUN apk update && apk add --no-cache \
    nginx \
    openssl

# Generate self-signed TLS certificate
RUN mkdir -p /etc/nginx/ssl && \
    openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/aareslan.key \
    -out /etc/nginx/ssl/aareslan.crt \
    -subj "/C=FR/ST=IDF/L=Paris/O=42/OU=42/CN=aareslan.42.fr"

COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY conf/default.conf /etc/nginx/http.d/default.conf

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]
