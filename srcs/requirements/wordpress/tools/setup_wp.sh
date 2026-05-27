#!/bin/sh
set -e

WP_PATH=/var/www/html
DB_PASSWORD=""
WP_ADMIN_PASSWORD=""
WP_USER_PASSWORD=""

if [ -f /run/secrets/db_password ]; then
  DB_PASSWORD="$(cat /run/secrets/db_password)"
fi

if [ -f /run/secrets/wp_admin_password ]; then
  WP_ADMIN_PASSWORD="$(cat /run/secrets/wp_admin_password)"
fi

if [ -f /run/secrets/wp_user_password ]; then
  WP_USER_PASSWORD="$(cat /run/secrets/wp_user_password)"
fi

: "${MYSQL_DATABASE:?MYSQL_DATABASE is required}"
: "${MYSQL_USER:?MYSQL_USER is required}"
: "${MYSQL_HOST:?MYSQL_HOST is required}"
: "${WP_URL:?WP_URL is required}"
: "${WP_TITLE:?WP_TITLE is required}"
: "${WP_ADMIN_USER:?WP_ADMIN_USER is required}"
: "${WP_ADMIN_EMAIL:?WP_ADMIN_EMAIL is required}"
: "${WP_USER:?WP_USER is required}"
: "${WP_USER_EMAIL:?WP_USER_EMAIL is required}"

mkdir -p "$WP_PATH"

until mysqladmin ping -h "$MYSQL_HOST" -u "$MYSQL_USER" -p"$DB_PASSWORD" --silent; do
  sleep 1
done

if [ ! -f "$WP_PATH/wp-config.php" ]; then
  wp core download --path="$WP_PATH" --allow-root
  wp config create --path="$WP_PATH" \
    --dbname="$MYSQL_DATABASE" \
    --dbuser="$MYSQL_USER" \
    --dbpass="$DB_PASSWORD" \
    --dbhost="$MYSQL_HOST" \
    --allow-root

  wp core install --path="$WP_PATH" \
    --url="$WP_URL" \
    --title="$WP_TITLE" \
    --admin_user="$WP_ADMIN_USER" \
    --admin_password="$WP_ADMIN_PASSWORD" \
    --admin_email="$WP_ADMIN_EMAIL" \
    --skip-email \
    --allow-root

  wp user create "$WP_USER" "$WP_USER_EMAIL" \
    --user_pass="$WP_USER_PASSWORD" \
    --role=author \
    --allow-root

  if [ -n "${REDIS_HOST:-}" ]; then
    wp config set WP_REDIS_HOST "$REDIS_HOST" --add --type=constant --path="$WP_PATH" --allow-root
    wp plugin install redis-cache --activate --allow-root
    wp redis enable --allow-root
  fi
fi

chown -R nobody:nobody "$WP_PATH"

exec php-fpm82 -F
