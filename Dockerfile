FROM php:8.4.15-fpm-alpine3.22

RUN apk --no-cache add\
    libpq \
    libzip \
    icu-libs \
    libpng

RUN set -ex \
    &&  apk add --nocache --virtual .build-deps \
        postgresql-dev \
        libzip-dev \
        libpng-dev \
        icu-dev \
        $PHPIZE_DEPS \
    \
    && docker-php-ext-install pdo pdo_pgsql zip bcmath intl gd opcache \
    \
    && pecl install redis \
    && docker-php-ext-enable redis \
    \
    && apk del .build-deps

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

RUN echo "opcache.enable=1" > /usr/local/etc/php/conf.d/opcache.ini \
    && echo "opcache.memory_consumption=128" >> /usr/local/etc/php/conf.d/opcache.ini

WORKDIR /var/www

CMD ["php-fpm"]
