#!/bin/sh
set -e

# Generate self-signed TLS certificate if not already present
if [ ! -f /etc/nginx/ssl/aareslan.crt ]; then
  openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/aareslan.key \
    -out /etc/nginx/ssl/aareslan.crt \
    -subj "/C=FR/ST=IDF/L=Paris/O=42/OU=42/CN=aareslan.42.fr"
fi

HOST=wordpress
PORT=9000
TIMEOUT=60
ELAPSED=0

echo "[wait-and-run] waiting for $HOST:$PORT (timeout ${TIMEOUT}s)"
while ! nc -z "$HOST" "$PORT" 2>/dev/null; do
  if [ "$ELAPSED" -ge "$TIMEOUT" ]; then
    echo "[wait-and-run] timeout waiting for $HOST:$PORT; starting nginx anyway"
    break
  fi
  sleep 2
  ELAPSED=$((ELAPSED + 2))
done

echo "[wait-and-run] starting nginx"
exec nginx -g 'daemon off;'
