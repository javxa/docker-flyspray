FROM php:8.2-apache

# ----------------------------
# System dependencies
# ----------------------------
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libzip-dev \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# ----------------------------
# PHP extensions required by Flyspray
# ----------------------------
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install \
        gd \
        mysqli \
        pdo \
        pdo_mysql \
        zip \
        opcache

# ----------------------------
# Apache modules
# ----------------------------
RUN a2enmod rewrite headers remoteip env

# ----------------------------
# Apache reverse proxy + HTTPS fix (Traefik)
# ----------------------------
RUN echo "\
RemoteIPHeader X-Forwarded-For\n\
RemoteIPTrustedProxy 172.16.0.0/12\n\
\n\
SetEnvIf X-Forwarded-Proto https HTTPS=on\n\
SetEnvIf X-Forwarded-Proto https SERVER_PORT=443\n\
SetEnvIf X-Forwarded-Proto https REQUEST_SCHEME=https\n\
SetEnv HTTPS on\n\
\n\
UseCanonicalPhysicalPort On\n\
" > /etc/apache2/conf-available/reverse-proxy.conf \
    && a2enconf reverse-proxy

# ----------------------------
# Set Apache document root to /app
# ----------------------------
ENV APACHE_DOCUMENT_ROOT=/app

RUN sed -ri -e 's!/var/www/html!/app!g' \
    /etc/apache2/sites-available/*.conf \
    /etc/apache2/apache2.conf \
    /etc/apache2/conf-available/*.conf

# ----------------------------
# Allow access to /app
# ----------------------------
RUN echo "\
<Directory /app>\n\
    AllowOverride All\n\
    Require all granted\n\
</Directory>\n" > /etc/apache2/conf-available/app.conf \
    && a2enconf app

# ----------------------------
# Reverse proxy + HTTPS fix (Traefik)
# ----------------------------
RUN echo "\
RemoteIPHeader X-Forwarded-For\n\
RemoteIPTrustedProxy 172.16.0.0/12\n\
SetEnvIf X-Forwarded-Proto https HTTPS=on\n\
SetEnvIf X-Forwarded-Proto https SERVER_PORT=443\n\
" > /etc/apache2/conf-available/reverse-proxy.conf \
    && a2enconf reverse-proxy

# ----------------------------
# Install Flyspray into /app
# ----------------------------
WORKDIR /app

RUN rm -rf * \
    && git clone https://github.com/Flyspray/flyspray.git .

# ----------------------------
# Composer
# ----------------------------
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

RUN composer install --no-interaction --prefer-dist

# ----------------------------
# Permissions
# ----------------------------
RUN chown -R www-data:www-data /app

# ----------------------------
# Debug file for reverse proxy diagnostics
# ----------------------------
RUN echo "<?php\n\
var_dump([\n\
  'HTTPS' => \$_SERVER['HTTPS'] ?? null,\n\
  'SERVER_PORT' => \$_SERVER['SERVER_PORT'] ?? null,\n\
  'REQUEST_SCHEME' => \$_SERVER['REQUEST_SCHEME'] ?? null,\n\
]);\n\
" > /app/proxy-debug.php

# ----------------------------
# Safe reverse-proxy HTTPS fix for PHP apps behind Traefik
# ----------------------------
RUN cat > /usr/local/etc/php/conf.d/99-proxyfix.ini <<'EOF'
auto_prepend_file=/app/proxyfix.php
EOF

RUN cat > /app/proxyfix.php <<'EOF'
<?php
if (isset($_SERVER['HTTP_X_FORWARDED_PROTO']) &&
    $_SERVER['HTTP_X_FORWARDED_PROTO'] === 'https') {
    $_SERVER['HTTPS'] = 'on';
}

$_SERVER['REQUEST_SCHEME'] = 'https';
$_SERVER['SERVER_PORT'] = 443;
EOF

# ----------------------------
# Fix Apache index routing for Flyspray
# ----------------------------
RUN printf '%s\n' \
'DirectoryIndex index.php index.html' \
> /etc/apache2/conf-available/dirindex.conf \
&& a2enconf dirindex

# ----------------------------
# Persistent volumes
# ----------------------------
VOLUME ["/app/attachments", "/app/cache", "/app/setup"]

# ----------------------------
# Run Apache
# ----------------------------
CMD ["apache2-foreground"]