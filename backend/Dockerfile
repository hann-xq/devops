FROM php:8.4-fpm

RUN apt-get update && apt-get install -y unzip libpq-dev && docker-php-ext-install pdo pdo_pgsql

COPY --from=composer:latest /usr/bin/composer /usr/local/bin/composer

COPY . /var/www
WORKDIR /var/www

RUN chown -R www-data: /var/www

RUN composer install

RUN cp .env.example .env

RUN php artisan key:generate

RUN chmod +x ./entrypoint.sh

EXPOSE 9000

ENTRYPOINT [ "./entrypoint.sh" ]

CMD ["php-fpm"]

# this is for the assessment