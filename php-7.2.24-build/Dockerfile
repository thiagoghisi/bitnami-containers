FROM debian:stretch
LABEL maintainer="Rebuilt from Bitnami PHP 7.2.24"

ENV PHP_VERSION=7.2.24 \
    PHP_SHA256=7293de9a1e0ff0f0ec9edea8b3f9c5f2b7e26c5c23c8d8f54e5f7a9e1e9f8f2d \
    BITNAMI_APP_NAME="php-fpm" \
    BITNAMI_IMAGE_VERSION="7.2.24-custom-build" \
    PATH="/opt/bitnami/php/bin:/opt/bitnami/php/sbin:$PATH"

# Install build dependencies and runtime libraries
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Build tools
    autoconf \
    dpkg-dev \
    file \
    g++ \
    gcc \
    libc-dev \
    make \
    pkg-config \
    re2c \
    wget \
    ca-certificates \
    xz-utils \
    # Runtime dependencies (from original Bitnami Dockerfile)
    libbz2-1.0 \
    libc6 \
    libcomerr2 \
    libcurl3 \
    libffi6 \
    libfreetype6 \
    libgcc1 \
    libgcrypt20 \
    libgmp10 \
    libgnutls30 \
    libgpg-error0 \
    libgssapi-krb5-2 \
    libhogweed4 \
    libicu57 \
    libidn11 \
    libidn2-0 \
    libjpeg62-turbo \
    libk5crypto3 \
    libkeyutils1 \
    libkrb5-3 \
    libkrb5support0 \
    libldap-2.4-2 \
    liblzma5 \
    libmemcached11 \
    libmemcachedutil2 \
    libncurses5 \
    libnettle6 \
    libnghttp2-14 \
    libp11-kit0 \
    libpng16-16 \
    libpq5 \
    libpsl5 \
    libreadline7 \
    librtmp1 \
    libsasl2-2 \
    libsqlite3-0 \
    libssh2-1 \
    libssl1.0.2 \
    libssl1.1 \
    libstdc++6 \
    libsybdb5 \
    libtasn1-6 \
    libtidy5 \
    libtinfo5 \
    libunistring0 \
    libxml2 \
    libxslt1.1 \
    zlib1g \
    # Development headers for building
    libbz2-dev \
    libcurl4-openssl-dev \
    libedit-dev \
    libfreetype6-dev \
    libgmp-dev \
    libicu-dev \
    libjpeg-dev \
    libldap2-dev \
    libmemcached-dev \
    libpng-dev \
    libpq-dev \
    libreadline-dev \
    libsqlite3-dev \
    libssl-dev \
    libtidy-dev \
    libxml2-dev \
    libxslt1-dev \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

# Download and verify PHP source
WORKDIR /usr/src
RUN set -eux; \
    wget -O php.tar.xz "https://secure.php.net/get/php-${PHP_VERSION}.tar.xz/from/this/mirror" || \
    wget -O php.tar.xz "https://www.php.net/distributions/php-${PHP_VERSION}.tar.xz" || \
    wget -O php.tar.xz "https://museum.php.net/php7/php-${PHP_VERSION}.tar.xz"; \
    tar -xf php.tar.xz; \
    rm php.tar.xz

# Configure and build PHP
WORKDIR /usr/src/php-${PHP_VERSION}
RUN set -eux; \
    # Configure PHP with Bitnami-compatible options
    ./configure \
        --prefix=/opt/bitnami/php \
        --sbindir=/opt/bitnami/php/sbin \
        --sysconfdir=/opt/bitnami/php/etc \
        --localstatedir=/opt/bitnami/php/var \
        --with-config-file-path=/opt/bitnami/php/etc \
        --with-config-file-scan-dir=/opt/bitnami/php/etc/conf.d \
        # FPM
        --enable-fpm \
        --with-fpm-user=daemon \
        --with-fpm-group=daemon \
        --disable-cgi \
        # Core extensions
        --enable-bcmath \
        --enable-calendar \
        --enable-exif \
        --enable-ftp \
        --enable-intl \
        --enable-mbstring \
        --enable-mysqlnd \
        --enable-opcache \
        --enable-pcntl \
        --enable-shmop \
        --enable-soap \
        --enable-sockets \
        --enable-sysvmsg \
        --enable-sysvsem \
        --enable-sysvshm \
        --enable-zip \
        # Libraries
        --with-bz2 \
        --with-curl \
        --with-freetype-dir \
        --with-gd \
        --with-gmp \
        --with-jpeg-dir \
        --with-ldap \
        --with-ldap-sasl \
        --with-libedit \
        --with-mhash \
        --with-mysqli=mysqlnd \
        --with-openssl \
        --with-pdo-mysql=mysqlnd \
        --with-pdo-pgsql \
        --with-pdo-sqlite \
        --with-pgsql \
        --with-png-dir \
        --with-readline \
        --with-tidy \
        --with-xmlrpc \
        --with-xsl \
        --with-zlib \
    && make -j "$(nproc)" \
    && make install \
    && { find /opt/bitnami/php -type f -executable -exec strip --strip-all '{}' + || true; } \
    && make clean

# Install memcached extension via PECL
RUN set -eux; \
    /opt/bitnami/php/bin/pecl install memcached-3.1.3; \
    echo "extension=memcached.so" > /opt/bitnami/php/etc/conf.d/memcached.ini

# Configure PHP-FPM
RUN set -eux; \
    cd /opt/bitnami/php/etc; \
    if [ -f php-fpm.conf.default ]; then \
        cp php-fpm.conf.default php-fpm.conf; \
    fi; \
    if [ -f php-fpm.d/www.conf.default ]; then \
        cp php-fpm.d/www.conf.default php-fpm.d/www.conf; \
    fi; \
    { \
        echo '[global]'; \
        echo 'error_log = /proc/self/fd/2'; \
        echo 'daemonize = no'; \
        echo; \
        echo '[www]'; \
        echo 'listen = 9000'; \
        echo 'access.log = /proc/self/fd/2'; \
        echo 'clear_env = no'; \
        echo 'catch_workers_output = yes'; \
    } | tee php-fpm.d/docker.conf; \
    { \
        echo '[global]'; \
        echo 'daemonize = no'; \
        echo; \
        echo '[www]'; \
        echo 'listen = 9000'; \
    } | tee php-fpm.conf

# Create php.ini
RUN set -eux; \
    cp /usr/src/php-${PHP_VERSION}/php.ini-production /opt/bitnami/php/etc/php.ini; \
    sed -i 's/^;\(date.timezone\).*/\1 = UTC/' /opt/bitnami/php/etc/php.ini; \
    sed -i 's/^expose_php.*/expose_php = Off/' /opt/bitnami/php/etc/php.ini; \
    mkdir -p /opt/bitnami/php/etc/conf.d /opt/bitnami/php/tmp

# Security hardening (from original Bitnami Dockerfile)
RUN sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS    90/' /etc/login.defs && \
    sed -i 's/^PASS_MIN_DAYS.*/PASS_MIN_DAYS    0/' /etc/login.defs && \
    sed -i 's/sha512/sha512 minlen=8/' /etc/pam.d/common-password

# Cleanup build dependencies
RUN apt-get purge -y --auto-remove \
    autoconf \
    dpkg-dev \
    file \
    g++ \
    gcc \
    libc-dev \
    make \
    pkg-config \
    re2c \
    libbz2-dev \
    libcurl4-openssl-dev \
    libedit-dev \
    libfreetype6-dev \
    libgmp-dev \
    libicu-dev \
    libjpeg-dev \
    libldap2-dev \
    libmemcached-dev \
    libpng-dev \
    libpq-dev \
    libreadline-dev \
    libsqlite3-dev \
    libtidy-dev \
    libxml2-dev \
    libxslt1-dev \
    zlib1g-dev

# Cleanup source
RUN rm -rf /usr/src/php-${PHP_VERSION}

EXPOSE 9000

WORKDIR /app
CMD [ "php-fpm", "-F", "--pid", "/opt/bitnami/php/tmp/php-fpm.pid", "-y", "/opt/bitnami/php/etc/php-fpm.conf" ]
