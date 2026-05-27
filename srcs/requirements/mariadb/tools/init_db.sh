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

  mariadbd --user=mysql --datadir=/var/lib/mysql \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  pid="$!"

  for i in $(seq 1 30); do
    if mysqladmin ping --socket=/run/mysqld/mysqld.sock --silent; then
      break
    fi
    sleep 1
  done

  mysql --socket=/run/mysqld/mysqld.sock \
    -e "CREATE DATABASE IF NOT EXISTS \`$MYSQL_DATABASE\`;"
  mysql --socket=/run/mysqld/mysqld.sock \
    -e "CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%' IDENTIFIED BY '$DB_PASSWORD';"
  mysql --socket=/run/mysqld/mysqld.sock \
    -e "GRANT ALL PRIVILEGES ON \`$MYSQL_DATABASE\`.* TO '$MYSQL_USER'@'%';"
  mysql --socket=/run/mysqld/mysqld.sock \
    -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '$DB_ROOT_PASSWORD';"
  mysql --socket=/run/mysqld/mysqld.sock -e "FLUSH PRIVILEGES;"

  mysqladmin --socket=/run/mysqld/mysqld.sock shutdown
  wait "$pid"
fi

exec mariadbd --user=mysql --datadir=/var/lib/mysql --bind-address=0.0.0.0 --port=3306
