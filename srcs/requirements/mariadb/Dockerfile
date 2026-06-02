FROM alpine:3.19

RUN sed -i 's/https/http/g' /etc/apk/repositories && \
    apk update && apk add --no-cache \
    mariadb \
    mariadb-client

# Create necessary directories
RUN mkdir -p /var/lib/mysql /run/mysqld && \
    chown -R mysql:mysql /var/lib/mysql /run/mysqld

COPY conf/my.cnf /etc/my.cnf.d/inception.cnf
COPY tools/init_db.sh /init_db.sh
RUN chmod +x /init_db.sh

EXPOSE 3306

ENTRYPOINT ["/init_db.sh"]
