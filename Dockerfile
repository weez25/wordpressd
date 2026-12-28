FROM alpine:latest

RUN apk add --no-cache lighttpd php85 php85-fpm \
  php85-pdo \
  php85-pdo_sqlite \
  php85-curl \
  php85-dom \
  php85-exif \
  php85-fileinfo \
  php85-pecl-igbinary \
  php85-pecl-imagick imagemagick \
  php85-intl \
  php85-mbstring \
  php85-openssl \
  php85-xml \
  php85-zip

ADD lighttpd.conf /etc/lighttpd/lighttpd.conf
RUN mkdir -p /var/lib/lighttpd/cache/compress
RUN chown -R lighttpd:lighttpd /var/lib/lighttpd/cache

RUN sed -i 's/nobody/lighttpd/g' /etc/php85/php-fpm.d/www.conf
RUN wget -O /tmp/wordpress.tar.gz https://wordpress.org/latest.tar.gz
RUN tar -xzf /tmp/wordpress.tar.gz -C /var/www/localhost/htdocs
RUN chown -R lighttpd:lighttpd /var/www/localhost/htdocs/wordpress

RUN wget -O /tmp/sqlite-database-integration.zip https://downloads.wordpress.org/plugin/sqlite-database-integration.latest-stable.zip
RUN unzip /tmp/sqlite-database-integration.zip -d /var/www/localhost/htdocs/wordpress/wp-content/plugins
RUN chown -R lighttpd:lighttpd /var/www/localhost/htdocs/wordpress/wp-content/plugins/sqlite-database-integration
RUN cp /var/www/localhost/htdocs/wordpress/wp-content/plugins/sqlite-database-integration/db.copy /var/www/localhost/htdocs/wordpress/wp-content/db.php
RUN chown lighttpd:lighttpd /var/www/localhost/htdocs/wordpress/wp-content/db.php
RUN cp /var/www/localhost/htdocs/wordpress/wp-config-sample.php /var/www/localhost/htdocs/wordpress/wp-config.php
RUN chown lighttpd:lighttpd /var/www/localhost/htdocs/wordpress/wp-config.php

ADD entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
