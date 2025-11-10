#!/bin/bash
set -euo pipefail

#############################################################################
# PHP 7.2.24 Build Script for Bitnami WordPress
# This script compiles PHP 7.2.24 from source and installs it to /opt/bitnami
#############################################################################

PHP_VERSION="7.2.24"
INSTALL_PREFIX="/opt/bitnami"
BUILD_DIR="/tmp/php-build"

echo "========================================"
echo "PHP ${PHP_VERSION} Build Script"
echo "Target: ${INSTALL_PREFIX}/php"
echo "========================================"

# Check if running as root or with sudo
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: This script must be run as root or with sudo"
    exit 1
fi

# Backup existing PHP installation
echo ""
echo "[1/6] Backing up existing PHP installation..."
if [ -d "${INSTALL_PREFIX}/php" ]; then
    BACKUP_DIR="${INSTALL_PREFIX}/php.backup.$(date +%Y%m%d_%H%M%S)"
    echo "Creating backup at: ${BACKUP_DIR}"
    cp -a "${INSTALL_PREFIX}/php" "${BACKUP_DIR}"
    echo "Backup completed successfully"
else
    echo "No existing PHP installation found"
fi

# Install build dependencies
echo ""
echo "[2/6] Installing build dependencies..."
apt-get update
apt-get install -y --no-install-recommends \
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
    zlib1g-dev

echo "Build dependencies installed"

# Download PHP source
echo ""
echo "[3/6] Downloading PHP ${PHP_VERSION} source code..."
mkdir -p "${BUILD_DIR}"
cd "${BUILD_DIR}"

# Try multiple download sources
if ! wget -O php.tar.xz "https://www.php.net/distributions/php-${PHP_VERSION}.tar.xz" 2>/dev/null; then
    echo "Primary source failed, trying museum.php.net..."
    if ! wget -O php.tar.xz "https://museum.php.net/php7/php-${PHP_VERSION}.tar.xz" 2>/dev/null; then
        echo "ERROR: Failed to download PHP source from all mirrors"
        exit 1
    fi
fi

echo "Download completed, extracting..."
tar -xf php.tar.xz
cd "php-${PHP_VERSION}"

# Configure PHP
echo ""
echo "[4/6] Configuring PHP with Bitnami-compatible options..."
./configure \
    --prefix="${INSTALL_PREFIX}/php" \
    --sbindir="${INSTALL_PREFIX}/php/sbin" \
    --sysconfdir="${INSTALL_PREFIX}/php/etc" \
    --localstatedir="${INSTALL_PREFIX}/php/var" \
    --with-config-file-path="${INSTALL_PREFIX}/php/etc" \
    --with-config-file-scan-dir="${INSTALL_PREFIX}/php/etc/conf.d" \
    --enable-fpm \
    --with-fpm-user=daemon \
    --with-fpm-group=daemon \
    --disable-cgi \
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
    --with-zlib

echo "Configuration completed"

# Compile PHP
echo ""
echo "[5/6] Compiling PHP (this may take 10-30 minutes)..."
NCPUS=$(nproc)
echo "Using ${NCPUS} CPU cores for compilation..."
make -j "${NCPUS}"

echo "Compilation completed"

# Install PHP
echo ""
echo "[6/6] Installing PHP to ${INSTALL_PREFIX}/php..."
make install

# Strip binaries to reduce size
find "${INSTALL_PREFIX}/php" -type f -executable -exec strip --strip-all '{}' + 2>/dev/null || true

# Create php.ini if it doesn't exist
if [ ! -f "${INSTALL_PREFIX}/php/etc/php.ini" ]; then
    echo "Creating default php.ini..."
    cp php.ini-production "${INSTALL_PREFIX}/php/etc/php.ini"
    sed -i 's/^;\(date.timezone\).*/\1 = UTC/' "${INSTALL_PREFIX}/php/etc/php.ini"
    sed -i 's/^expose_php.*/expose_php = Off/' "${INSTALL_PREFIX}/php/etc/php.ini"
fi

# Create configuration directories
mkdir -p "${INSTALL_PREFIX}/php/etc/conf.d"
mkdir -p "${INSTALL_PREFIX}/php/tmp"

# Setup PHP-FPM configuration
if [ -f "${INSTALL_PREFIX}/php/etc/php-fpm.conf.default" ] && [ ! -f "${INSTALL_PREFIX}/php/etc/php-fpm.conf" ]; then
    cp "${INSTALL_PREFIX}/php/etc/php-fpm.conf.default" "${INSTALL_PREFIX}/php/etc/php-fpm.conf"
fi

if [ -f "${INSTALL_PREFIX}/php/etc/php-fpm.d/www.conf.default" ] && [ ! -f "${INSTALL_PREFIX}/php/etc/php-fpm.d/www.conf" ]; then
    cp "${INSTALL_PREFIX}/php/etc/php-fpm.d/www.conf.default" "${INSTALL_PREFIX}/php/etc/php-fpm.d/www.conf"
fi

echo ""
echo "========================================"
echo "PHP ${PHP_VERSION} installation completed!"
echo "========================================"
echo ""
echo "Installation path: ${INSTALL_PREFIX}/php"
echo "PHP version:"
"${INSTALL_PREFIX}/php/bin/php" -v
echo ""
echo "Next steps:"
echo "1. Install New Relic agent (now compatible with PHP 7.2.24)"
echo "2. Restart PHP-FPM and Apache:"
echo "   sudo ${INSTALL_PREFIX}/ctlscript.sh restart php-fpm"
echo "   sudo ${INSTALL_PREFIX}/ctlscript.sh restart apache"
echo ""
echo "To rollback if needed:"
if [ -n "${BACKUP_DIR:-}" ]; then
    echo "   sudo rm -rf ${INSTALL_PREFIX}/php"
    echo "   sudo mv ${BACKUP_DIR} ${INSTALL_PREFIX}/php"
    echo "   sudo ${INSTALL_PREFIX}/ctlscript.sh restart"
fi
echo ""

# Cleanup
echo "Cleaning up build directory..."
cd /
rm -rf "${BUILD_DIR}"

echo "Build script completed successfully!"
