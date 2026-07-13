FROM php:8.3-fpm-alpine

# System packages
RUN apk add --no-cache curl unzip

# PHP extensions for MariaDB / MySQL
RUN docker-php-ext-install pdo pdo_mysql mysqli

# Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Working directory for Composer packages
WORKDIR /var/www

# PHPMailer, ready to use out of the box
RUN composer require phpmailer/phpmailer --no-interaction

# Permissions
RUN chown -R www-data:www-data /var/www
