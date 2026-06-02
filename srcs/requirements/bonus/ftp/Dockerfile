FROM alpine:3.19

RUN sed -i 's/https/http/g' /etc/apk/repositories && \
    apk add --no-cache vsftpd openssl

COPY conf/vsftpd.conf /etc/vsftpd/vsftpd.conf
COPY tools/start_ftp.sh /start_ftp.sh
RUN chmod +x /start_ftp.sh

EXPOSE 21 21000-21010

CMD ["/start_ftp.sh"]
