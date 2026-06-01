#!/bin/sh
set -e

FTP_PASSWORD=""

if [ -f /run/secrets/ftp_password ]; then
  FTP_PASSWORD="$(cat /run/secrets/ftp_password)"
fi

: "${FTP_USER:?FTP_USER is required}"
: "${FTP_HOST:?FTP_HOST is required}"

mkdir -p /var/run/vsftpd/empty
mkdir -p /var/www/html

if ! id "$FTP_USER" >/dev/null 2>&1; then
  adduser -D -h /var/www/html -s /sbin/nologin "$FTP_USER"
fi
echo "$FTP_USER:$FTP_PASSWORD" | chpasswd
chown -R "$FTP_USER":"$FTP_USER" /var/www/html

if [ -n "${FTP_PASV_MIN:-}" ] && [ -n "${FTP_PASV_MAX:-}" ]; then
  sed -i "s/^pasv_min_port=.*/pasv_min_port=$FTP_PASV_MIN/" /etc/vsftpd/vsftpd.conf
  sed -i "s/^pasv_max_port=.*/pasv_max_port=$FTP_PASV_MAX/" /etc/vsftpd/vsftpd.conf
fi

# Resolve hostname to IP (vsftpd requires numeric IP for pasv_address)
PASV_IP="127.0.0.1"
RESOLVED=$(getent hosts "$FTP_HOST" 2>/dev/null | awk '{print $1}')
if [ -n "$RESOLVED" ]; then
  PASV_IP="$RESOLVED"
fi

if grep -q "^pasv_address=" /etc/vsftpd/vsftpd.conf; then
  sed -i "s/^pasv_address=.*/pasv_address=$PASV_IP/" /etc/vsftpd/vsftpd.conf
else
  echo "pasv_address=$PASV_IP" >> /etc/vsftpd/vsftpd.conf
fi

# Disable active mode (PORT) to avoid priv_sock issues in Docker
echo "port_enable=NO" >> /etc/vsftpd/vsftpd.conf

exec vsftpd /etc/vsftpd/vsftpd.conf

