#!/bin/sh
set -e

WP_PATH=/var/www/html
DB_PASSWORD=""
DB_ROOT_PASSWORD=""
WP_ADMIN_PASSWORD=""
WP_USER_PASSWORD=""

if [ -f /run/secrets/db_password ]; then
  DB_PASSWORD="$(cat /run/secrets/db_password)"
fi

if [ -f /run/secrets/db_root_password ]; then
  DB_ROOT_PASSWORD="$(cat /run/secrets/db_root_password)"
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

  # Use increased memory for WP-CLI PHP execution
WPCLI="php -d memory_limit=256M /usr/local/bin/wp"

do_wp_setup() {
  until mysqladmin ping -h "$MYSQL_HOST" -u root -p"$DB_ROOT_PASSWORD" --silent; do
    sleep 1
  done

  mysql -h "$MYSQL_HOST" -u root -p"$DB_ROOT_PASSWORD" \
    -e "CREATE DATABASE IF NOT EXISTS $MYSQL_DATABASE;"
  mysql -h "$MYSQL_HOST" -u root -p"$DB_ROOT_PASSWORD" \
    -e "CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%' IDENTIFIED BY '$DB_PASSWORD';"
  mysql -h "$MYSQL_HOST" -u root -p"$DB_ROOT_PASSWORD" \
    -e "GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '$MYSQL_USER'@'%';"
  mysql -h "$MYSQL_HOST" -u root -p"$DB_ROOT_PASSWORD" \
    -e "FLUSH PRIVILEGES;"

  if [ ! -f "$WP_PATH/wp-config.php" ] || [ ! -f "$WP_PATH/index.php" ]; then
    TMP_DIR="$(mktemp -d)"
    wget -q -O "$TMP_DIR/wordpress.tar.gz" "https://wordpress.org/wordpress-6.5.2.tar.gz" || true
    if [ -f "$TMP_DIR/wordpress.tar.gz" ]; then
      tar -xzf "$TMP_DIR/wordpress.tar.gz" -C "$TMP_DIR"
      cp -a "$TMP_DIR/wordpress"/. "$WP_PATH"/
      rm -rf "$TMP_DIR"
    fi

    $WPCLI config create --path="$WP_PATH" \
      --dbname="$MYSQL_DATABASE" \
      --dbuser="$MYSQL_USER" \
      --dbpass="$DB_PASSWORD" \
      --dbhost="$MYSQL_HOST" \
      --allow-root || true

    $WPCLI core install --path="$WP_PATH" \
      --url="$WP_URL" \
      --title="$WP_TITLE" \
      --admin_user="$WP_ADMIN_USER" \
      --admin_password="$WP_ADMIN_PASSWORD" \
      --admin_email="$WP_ADMIN_EMAIL" \
      --skip-email \
      --allow-root || true

    $WPCLI user create "$WP_USER" "$WP_USER_EMAIL" \
      --user_pass="$WP_USER_PASSWORD" \
      --role=author \
      --path="$WP_PATH" \
      --allow-root || true

    if [ -n "${REDIS_HOST:-}" ]; then
      $WPCLI config set WP_REDIS_HOST "$REDIS_HOST" --add --type=constant --path="$WP_PATH" --allow-root || true
      $WPCLI plugin install redis-cache --activate --path="$WP_PATH" --allow-root || true
      $WPCLI redis enable --path="$WP_PATH" --allow-root || true
    fi
  fi

  chown -R nobody:nobody "$WP_PATH" || true
}

# If WordPress files are missing, run setup in background while we start php-fpm
if [ ! -f "$WP_PATH/wp-config.php" ] || [ ! -f "$WP_PATH/index.php" ]; then
  echo "[setup_wp] WordPress not found. Bootstrapping in background."
  do_wp_setup &
else
  chown -R nobody:nobody "$WP_PATH" || true
fi

# Start php-fpm as the main process so Nginx can connect immediately
exec php-fpm82 -F
