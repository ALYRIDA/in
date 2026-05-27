FROM alpine:3.19

RUN apk add --no-cache nginx

COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY conf/default.conf /etc/nginx/http.d/default.conf
COPY conf/html /var/www/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
