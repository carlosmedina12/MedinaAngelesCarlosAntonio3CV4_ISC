FROM php:8.2-apache

RUN apt-get update && apt-get install -y libpq-dev \
    && docker-php-ext-install pdo_pgsql pgsql \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN a2enmod rewrite

COPY index.html styles.css script.js /var/www/html/
COPY api/ /var/www/html/api/
COPY assets/ /var/www/html/assets/

RUN chown -R www-data:www-data /var/www/html

EXPOSE 80