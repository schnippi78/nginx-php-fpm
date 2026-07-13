# nginx-php-fpm

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Docker Image](https://img.shields.io/badge/Docker%20Hub-schnippi78%2Fnginx--php--fpm-2496ED?logo=docker&logoColor=white)](https://hub.docker.com/r/schnippi78/nginx-php-fpm)
[![PHP 8.3](https://img.shields.io/badge/PHP-8.3--fpm--alpine-777BB4?logo=php&logoColor=white)](https://hub.docker.com/_/php)

A small, batteries-included **PHP 8.3-FPM** image (Alpine) meant to sit behind
an **nginx** reverse proxy in a typical `nginx + php-fpm + MariaDB` stack.

It is just the official [`php:8.3-fpm-alpine`](https://hub.docker.com/_/php)
image plus the few things almost every small PHP + MariaDB site needs, so you
don't have to bake your own:

- **MySQL/MariaDB drivers** — `pdo`, `pdo_mysql`, `mysqli`
- **[Composer](https://getcomposer.org/)** installed globally
- **[PHPMailer](https://github.com/PHPMailer/PHPMailer)** pre-installed in `/var/www`
- `curl` and `unzip`

> There is no nginx *inside* this image — the name reflects its role: the
> PHP-FPM half of an nginx + php-fpm setup. Pair it with an `nginx` container
> that forwards `.php` requests to `php-fpm:9000`.

## Quick start

```bash
docker run -d --name php-fpm \
  -v $(pwd)/app:/var/www \
  schnippi78/nginx-php-fpm:latest
```

PHP-FPM listens on port **9000** (the upstream default).

## Use behind nginx

A minimal nginx `server` block that hands `.php` files to this container
(service name `php-fpm` on a shared Docker network):

```nginx
server {
    listen 80;
    root /var/www/public;
    index index.php;

    location ~ \.php$ {
        fastcgi_pass php-fpm:9000;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
    }
}
```

### docker-compose sketch

```yaml
services:
  nginx:
    image: nginx:alpine
    ports: ["8080:80"]
    volumes:
      - ./app:/var/www
      - ./nginx.conf:/etc/nginx/conf.d/default.conf:ro
  php-fpm:
    image: schnippi78/nginx-php-fpm:latest
    volumes:
      - ./app:/var/www
```

## Building

```bash
docker build -t schnippi78/nginx-php-fpm:latest .
```

## License

MIT — see [LICENSE](LICENSE). The image is built on the official PHP Docker
image and bundles PHPMailer (LGPL-2.1); all upstream licenses apply to their
respective components.
