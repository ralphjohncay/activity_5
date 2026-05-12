# Official PHP image with Apache — web server + PHP runtime for Symfony
FROM php:8.3-apache-bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    libicu-dev \
    libzip-dev \
    unzip \
    zip \
    && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-configure intl \
    && docker-php-ext-install -j"$(nproc)" intl opcache pdo_mysql zip

RUN a2enmod rewrite headers

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ENV COMPOSER_ALLOW_SUPERUSER=1

COPY docker/apache/000-default.conf /etc/apache2/sites-available/000-default.conf

WORKDIR /var/www/html

COPY . .

RUN sed -i 's/\r$//' docker/docker-entrypoint.sh \
    && chmod +x docker/docker-entrypoint.sh \
    && composer install --no-interaction --optimize-autoloader \
    && mkdir -p var/cache var/log \
    && chown -R www-data:www-data var

ENTRYPOINT ["/var/www/html/docker/docker-entrypoint.sh"]
CMD ["apache2-foreground"]
