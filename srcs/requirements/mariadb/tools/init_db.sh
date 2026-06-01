#!/bin/sh
set -e

DB_ROOT_PASSWORD="${DB_ROOT_PASSWORD:-}"
DB_PASSWORD="${DB_PASSWORD:-}"

if [ -f /run/secrets/db_root_password ]; then
  DB_ROOT_PASSWORD="$(cat /run/secrets/db_root_password)"
fi

if [ -f /run/secrets/db_password ]; then
  DB_PASSWORD="$(cat /run/secrets/db_password)"
fi

: "${MYSQL_DATABASE:?MYSQL_DATABASE is required}"
: "${MYSQL_USER:?MYSQL_USER is required}"

if [ ! -d /var/lib/mysql/mysql ]; then
  mariadb-install-db --user=mysql --datadir=/var/lib/mysql

  unset MYSQL_HOST
  mariadbd --user=mysql --datadir=/var/lib/mysql \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  pid="$!"

  for i in $(seq 1 30); do
    if mysqladmin --no-defaults --protocol=socket --socket=/run/mysqld/mysqld.sock ping --silent; then
      break
    fi
    sleep 1
  done

  mysql --no-defaults --protocol=socket --socket=/run/mysqld/mysqld.sock <<EOF
CREATE DATABASE IF NOT EXISTS \`$MYSQL_DATABASE\`;
CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%' IDENTIFIED BY '$DB_PASSWORD';
GRANT ALL PRIVILEGES ON \`$MYSQL_DATABASE\`.* TO '$MYSQL_USER'@'%';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY '$DB_ROOT_PASSWORD';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
ALTER USER 'root'@'localhost' IDENTIFIED BY '$DB_ROOT_PASSWORD';
FLUSH PRIVILEGES;
EOF

  mysqladmin --no-defaults --protocol=socket --socket=/run/mysqld/mysqld.sock -u root -p"$DB_ROOT_PASSWORD" shutdown
  wait "$pid"
fi

exec mariadbd --user=mysql --datadir=/var/lib/mysql --skip-networking=0 --bind-address=0.0.0.0 --port=3306
