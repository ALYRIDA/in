FROM alpine:3.19

RUN sed -i 's/https/http/g' /etc/apk/repositories && \
    apk update && apk add --no-cache \
    nginx \
    openssl \
    netcat-openbsd

RUN mkdir -p /etc/nginx/ssl

COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY conf/default.conf /etc/nginx/http.d/default.conf
COPY tools/wait-and-run.sh /wait-and-run.sh
RUN chmod +x /wait-and-run.sh

EXPOSE 443

CMD ["sh", "/wait-and-run.sh"]
