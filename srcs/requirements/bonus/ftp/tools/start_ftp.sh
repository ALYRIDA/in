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

if [ ! -f /etc/ssl/private/vsftpd.pem ]; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/ssl/private/vsftpd.pem \
    -out /etc/ssl/private/vsftpd.pem \
    -subj "/C=FR/ST=IDF/L=Paris/O=42/OU=42/CN=$FTP_HOST"
fi

if ! id "$FTP_USER" >/dev/null 2>&1; then
  adduser -D -h /var/www/html -s /sbin/nologin "$FTP_USER"
fi
echo "$FTP_USER:$FTP_PASSWORD" | chpasswd

if [ -n "${FTP_PASV_MIN:-}" ] && [ -n "${FTP_PASV_MAX:-}" ]; then
  sed -i "s/^pasv_min_port=.*/pasv_min_port=$FTP_PASV_MIN/" /etc/vsftpd/vsftpd.conf
  sed -i "s/^pasv_max_port=.*/pasv_max_port=$FTP_PASV_MAX/" /etc/vsftpd/vsftpd.conf
fi

if grep -q "^pasv_address=" /etc/vsftpd/vsftpd.conf; then
  sed -i "s/^pasv_address=.*/pasv_address=$FTP_HOST/" /etc/vsftpd/vsftpd.conf
else
  echo "pasv_address=$FTP_HOST" >> /etc/vsftpd/vsftpd.conf
fi

exec vsftpd /etc/vsftpd/vsftpd.conf
