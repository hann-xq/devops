FROM php:8.4-fpm

COPY --from=composer:latest /usr/bin/composer /usr/local/bin/composer

WORKDIR /var/www

COPY ./ /var/www

EXPOSE 9000

CMD ["php-fpm"]
