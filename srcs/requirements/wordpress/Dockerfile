FROM debian:bookworm

RUN apt-get update && apt-get install -y \
  php7.4-fpm \
  php7.4-mysql \
  mariadb-client \
  # php8.2-curl \
  # php8.2-gd \
  # php8.2-intl \
  # php8.2-mbstring \
  # php8.2-soap \
  # php8.2-xml \
  # php8.2-zip \
  wget \
  curl \
  && rm -rf /var/lib/apt/lists/*


# Folder creation
RUN mkdir -p /run/php
RUN chown -R www-data:www-data /run/php  

WORKDIR /var/www/html

COPY conf/www.conf /etc/php/7.4/fpm/pool.d/

COPY tools/setup_wordpress.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/setup_wordpress.sh

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/setup_wordpress.sh"]