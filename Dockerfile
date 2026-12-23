FROM php:8.4-fpm

# Argumentos para casar as permissões dos arquivos com o usuário do host
# (evita arquivos criados como "root" que você não consegue editar).
ARG UID=1000
ARG GID=1000

# --- Dependências de sistema --------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
        git \
        curl \
        zip \
        unzip \
        libpng-dev \
        libjpeg-dev \
        libfreetype6-dev \
        libonig-dev \
        libxml2-dev \
        libzip-dev \
        libicu-dev \
        default-mysql-client \
    && rm -rf /var/lib/apt/lists/*

# --- Extensões do PHP necessárias para o Laravel ------------------------------
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
        pdo_mysql \
        mbstring \
        bcmath \
        gd \
        zip \
        exif \
        pcntl \
        intl \
        opcache

# --- Extensão Redis (via PECL) ------------------------------------------------
RUN pecl install redis \
    && docker-php-ext-enable redis

# --- Composer (copiado da imagem oficial) -------------------------------------
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# --- Node.js 22 + npm (para compilar assets / Vite) ---------------------------
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# --- Ajusta o usuário www-data para o mesmo UID/GID do host -------------------
# O PHP-FPM roda os workers como www-data, então os arquivos criados
# (por artisan, composer, uploads etc.) ficam com a sua permissão no host.
RUN usermod -u ${UID} www-data \
    && groupmod -g ${GID} www-data

WORKDIR /var/www
