FROM alpine:3.19

RUN sed -i 's/https/http/g' /etc/apk/repositories && \
    apk add --no-cache redis

COPY conf/redis.conf /etc/redis.conf

EXPOSE 6379

CMD ["redis-server", "/etc/redis.conf"]
