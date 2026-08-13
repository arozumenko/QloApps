FROM php:8.3-apache

RUN apt-get update && apt-get install -y --no-install-recommends \
        libpng-dev \
        libjpeg-dev \
        libfreetype6-dev \
        libzip-dev \
        libxml2-dev \
        libonig-dev \
        libicu-dev \
        libcurl4-openssl-dev \
        libssl-dev \
        unzip \
        git \
        default-mysql-client \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
        pdo_mysql \
        mysqli \
        gd \
        zip \
        soap \
        intl \
        mbstring \
        bcmath \
    && rm -rf /var/lib/apt/lists/*

RUN a2enmod rewrite headers expires

COPY php.ini /usr/local/etc/php/conf.d/zz-qloapps.ini

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html
