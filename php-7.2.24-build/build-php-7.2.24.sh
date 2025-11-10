#!/bin/bash
set -euo pipefail

#############################################################################
# PHP 7.2.24 Build Script for Bitnami WordPress (Production-Hardened)
#
# This script compiles PHP 7.2.24 from source with production-ready settings:
# - Versioned installation (/opt/bitnami/php-7.2.24)
# - Atomic symlink switching for zero-downtime rollback
# - All required dependencies for WordPress + New Relic
# - Proper permissions and ownership for Bitnami environment
# - Configuration validation before service restart
#
# IMPORTANT: For 4GB RAM instances with no swap, run this first:
#   sudo fallocate -l 2G /swapfile
#   sudo chmod 600 /swapfile
#   sudo mkswap /swapfile
#   sudo swapon /swapfile
#   free -h  # verify swap is active
#
#############################################################################

PHP_VERSION="7.2.24"
INSTALL_PREFIX="/opt/bitnami"
VERSIONED_INSTALL_DIR="${INSTALL_PREFIX}/php-${PHP_VERSION}"
BUILD_DIR="/tmp/php-build"

# Optional: Run test suite after compilation (adds 10-20 minutes)
# Benefits: Validates binary, catches arch-specific issues, tests core functions
# Set to "yes" to enable
RUN_TESTS="no"

echo "========================================"
echo "PHP ${PHP_VERSION} Build Script (Production)"
echo "Versioned install: ${VERSIONED_INSTALL_DIR}"
echo "Symlink target: ${INSTALL_PREFIX}/php -> php-${PHP_VERSION}"
echo "========================================"

# Check if running as root or with sudo
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: This script must be run as root or with sudo"
    exit 1
fi

# Check available memory and warn if no swap
echo ""
echo "System resources:"
free -h
SWAP_TOTAL=$(grep SwapTotal /proc/meminfo | awk '{print $2}')
if [ "$SWAP_TOTAL" -eq 0 ]; then
    echo ""
    echo "⚠️  WARNING: No swap detected! Compilation may fail on low-memory systems."
    echo "   Recommended: Create 2GB swap before continuing:"
    echo "   sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile"
    echo "   sudo mkswap /swapfile && sudo swapon /swapfile"
    echo ""
    read -p "Continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Backup existing PHP installation
echo ""
echo "[1/7] Backing up existing PHP installation..."
if [ -d "${INSTALL_PREFIX}/php" ] && [ ! -L "${INSTALL_PREFIX}/php" ]; then
    # Existing directory (not a symlink) - back it up
    BACKUP_DIR="${INSTALL_PREFIX}/php.backup.$(date +%Y%m%d_%H%M%S)"
    echo "Creating backup at: ${BACKUP_DIR}"
    cp -a "${INSTALL_PREFIX}/php" "${BACKUP_DIR}"
    echo "Backup completed: ${BACKUP_DIR}"
elif [ -L "${INSTALL_PREFIX}/php" ]; then
    # Already a symlink - show current target
    CURRENT_TARGET=$(readlink -f "${INSTALL_PREFIX}/php")
    echo "Current PHP is a symlink pointing to: ${CURRENT_TARGET}"
    echo "Symlink will be updated atomically after build completes"
else
    echo "No existing PHP installation found"
fi

# Install build dependencies
echo ""
echo "[2/7] Installing build dependencies..."
apt-get update
apt-get install -y --no-install-recommends \
    build-essential \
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
    libonig-dev \
    libpng-dev \
    libpq-dev \
    libreadline-dev \
    libsasl2-dev \
    libsqlite3-dev \
    libssl-dev \
    libtidy-dev \
    libxml2-dev \
    libxslt1-dev \
    libzip-dev \
    zlib1g-dev

echo "Build dependencies installed successfully"

# Download PHP source
echo ""
echo "[3/7] Downloading PHP ${PHP_VERSION} source code..."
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
echo "[4/7] Configuring PHP with Bitnami-compatible options..."
echo "Target directory: ${VERSIONED_INSTALL_DIR}"

# Use system pkg-config to avoid Bitnami path conflicts
export PKG_CONFIG=/usr/bin/pkg-config

./configure \
    --prefix="${VERSIONED_INSTALL_DIR}" \
    --sbindir="${VERSIONED_INSTALL_DIR}/sbin" \
    --sysconfdir="${VERSIONED_INSTALL_DIR}/etc" \
    --localstatedir="${VERSIONED_INSTALL_DIR}/var" \
    --with-config-file-path="${VERSIONED_INSTALL_DIR}/etc" \
    --with-config-file-scan-dir="${VERSIONED_INSTALL_DIR}/etc/conf.d" \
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
    --with-freetype-dir=/usr \
    --with-gd \
    --with-gmp \
    --with-jpeg-dir=/usr \
    --with-ldap \
    --with-ldap-sasl \
    --with-libedit \
    --with-mysqli=mysqlnd \
    --with-openssl=/usr \
    --with-pdo-mysql=mysqlnd \
    --with-pdo-pgsql \
    --with-pdo-sqlite \
    --with-pgsql \
    --with-readline \
    --with-tidy \
    --with-xmlrpc \
    --with-xsl \
    --with-zlib

echo "Configuration completed successfully"

# Compile PHP
echo ""
echo "[5/7] Compiling PHP (this may take 10-30 minutes depending on CPU)..."
NCPUS=$(nproc)
echo "Using ${NCPUS} CPU cores for parallel compilation"
make -j "${NCPUS}"

echo "Compilation completed"

# Optional: Run test suite
if [ "$RUN_TESTS" = "yes" ]; then
    echo ""
    echo "[5.5/7] Running PHP test suite (adds 10-20 minutes)..."
    echo "This validates the compiled binary and catches platform-specific issues"
    make test || {
        echo "⚠️  WARNING: Some tests failed, but build may still be usable"
        echo "Review test output above. Continue anyway? (Ctrl+C to abort)"
        sleep 5
    }
fi

# Install PHP to versioned directory
echo ""
echo "[6/7] Installing PHP to ${VERSIONED_INSTALL_DIR}..."
make install

# Strip binaries to reduce size
echo "Stripping debug symbols from binaries..."
find "${VERSIONED_INSTALL_DIR}" -type f -executable -exec strip --strip-all '{}' + 2>/dev/null || true

# Create directory structure and set permissions
echo "Creating directory structure..."
mkdir -p "${VERSIONED_INSTALL_DIR}/etc/conf.d"
mkdir -p "${VERSIONED_INSTALL_DIR}/tmp"
mkdir -p "${VERSIONED_INSTALL_DIR}/var/log"
mkdir -p "${VERSIONED_INSTALL_DIR}/var/run"

echo "Setting ownership (daemon:daemon)..."
chown -R daemon:daemon "${VERSIONED_INSTALL_DIR}/tmp"
chown -R daemon:daemon "${VERSIONED_INSTALL_DIR}/var"

# Create php.ini from production template
if [ ! -f "${VERSIONED_INSTALL_DIR}/etc/php.ini" ]; then
    echo "Creating production php.ini..."
    cp php.ini-production "${VERSIONED_INSTALL_DIR}/etc/php.ini"
    sed -i 's/^;\(date.timezone\).*/\1 = UTC/' "${VERSIONED_INSTALL_DIR}/etc/php.ini"
    sed -i 's/^expose_php.*/expose_php = Off/' "${VERSIONED_INSTALL_DIR}/etc/php.ini"
fi

# Setup PHP-FPM configuration
if [ -f "${VERSIONED_INSTALL_DIR}/etc/php-fpm.conf.default" ] && [ ! -f "${VERSIONED_INSTALL_DIR}/etc/php-fpm.conf" ]; then
    cp "${VERSIONED_INSTALL_DIR}/etc/php-fpm.conf.default" "${VERSIONED_INSTALL_DIR}/etc/php-fpm.conf"
fi

if [ -f "${VERSIONED_INSTALL_DIR}/etc/php-fpm.d/www.conf.default" ] && [ ! -f "${VERSIONED_INSTALL_DIR}/etc/php-fpm.d/www.conf" ]; then
    cp "${VERSIONED_INSTALL_DIR}/etc/php-fpm.d/www.conf.default" "${VERSIONED_INSTALL_DIR}/etc/php-fpm.d/www.conf"
fi

echo "Installation to versioned directory completed"

# Atomic symlink switch
echo ""
echo "[7/7] Switching symlink atomically..."

# If current /opt/bitnami/php is a directory (not symlink), move it out of the way
if [ -d "${INSTALL_PREFIX}/php" ] && [ ! -L "${INSTALL_PREFIX}/php" ]; then
    OLD_PHP="${INSTALL_PREFIX}/php.replaced.$(date +%s)"
    echo "Moving old directory to: ${OLD_PHP}"
    mv "${INSTALL_PREFIX}/php" "${OLD_PHP}"
fi

# If current /opt/bitnami/php is a symlink, rename it
if [ -L "${INSTALL_PREFIX}/php" ]; then
    OLD_SYMLINK="${INSTALL_PREFIX}/php.previous.$(date +%s)"
    echo "Saving previous symlink as: ${OLD_SYMLINK}"
    mv "${INSTALL_PREFIX}/php" "${OLD_SYMLINK}"
fi

# Create new symlink atomically
echo "Creating symlink: ${INSTALL_PREFIX}/php -> ${VERSIONED_INSTALL_DIR}"
ln -sfn "${VERSIONED_INSTALL_DIR}" "${INSTALL_PREFIX}/php"

# Verify symlink
SYMLINK_TARGET=$(readlink -f "${INSTALL_PREFIX}/php")
if [ "$SYMLINK_TARGET" != "${VERSIONED_INSTALL_DIR}" ]; then
    echo "ERROR: Symlink verification failed!"
    echo "Expected: ${VERSIONED_INSTALL_DIR}"
    echo "Got: ${SYMLINK_TARGET}"
    exit 1
fi

echo "Symlink created successfully"

# Verify installation
echo ""
echo "========================================"
echo "Verifying PHP installation..."
echo "========================================"

# Test PHP binary
echo ""
echo "PHP version:"
"${INSTALL_PREFIX}/php/bin/php" -v

# Test PHP-FPM configuration
echo ""
echo "Testing PHP-FPM configuration:"
if "${INSTALL_PREFIX}/php/sbin/php-fpm" -t; then
    echo "✓ PHP-FPM configuration is valid"
else
    echo "✗ PHP-FPM configuration test FAILED"
    echo "  Please review configuration before restarting services"
    exit 1
fi

# List compiled extensions
echo ""
echo "Installed extensions:"
"${INSTALL_PREFIX}/php/bin/php" -m | column

# Verify critical extensions
echo ""
echo "Verifying critical extensions for WordPress:"
REQUIRED_EXTS="mbstring gd curl pdo_mysql zip openssl xsl intl mysqli"
MISSING_EXTS=""
for ext in $REQUIRED_EXTS; do
    if "${INSTALL_PREFIX}/php/bin/php" -m | grep -q "^${ext}$"; then
        echo "  ✓ ${ext}"
    else
        echo "  ✗ ${ext} (MISSING)"
        MISSING_EXTS="${MISSING_EXTS} ${ext}"
    fi
done

if [ -n "$MISSING_EXTS" ]; then
    echo ""
    echo "⚠️  WARNING: Missing extensions:${MISSING_EXTS}"
    echo "WordPress may not function correctly without these extensions"
fi

echo ""
echo "========================================"
echo "PHP ${PHP_VERSION} installation completed successfully!"
echo "========================================"
echo ""
echo "Installation path: ${VERSIONED_INSTALL_DIR}"
echo "Symlink: ${INSTALL_PREFIX}/php -> $(basename ${VERSIONED_INSTALL_DIR})"
echo ""
echo "Next steps:"
echo ""
echo "1. Restart PHP-FPM and Apache:"
echo "   sudo ${INSTALL_PREFIX}/ctlscript.sh restart php-fpm"
echo "   sudo ${INSTALL_PREFIX}/ctlscript.sh restart apache"
echo ""
echo "2. Verify WordPress is working:"
echo "   - Check your site loads correctly"
echo "   - Visit WordPress Admin → Tools → Site Health"
echo "   - Verify PHP version shows 7.2.24"
echo ""
echo "3. Install New Relic PHP agent:"
echo "   - Use: ${INSTALL_PREFIX}/php/bin/phpize"
echo "   - Agent must match PHP 7.2 ABI"
echo ""
echo "4. Create a phpinfo.php test page (remove after testing):"
echo "   echo '<?php phpinfo(); ?>' | sudo tee ${INSTALL_PREFIX}/wordpress/htdocs/phpinfo.php"
echo ""
echo "To rollback if needed:"
if [ -n "${BACKUP_DIR:-}" ]; then
    echo "   sudo ${INSTALL_PREFIX}/ctlscript.sh stop"
    echo "   sudo rm -f ${INSTALL_PREFIX}/php"
    echo "   sudo mv ${BACKUP_DIR} ${INSTALL_PREFIX}/php"
    echo "   sudo ${INSTALL_PREFIX}/ctlscript.sh start"
elif [ -L "${OLD_SYMLINK:-}" ]; then
    echo "   sudo ${INSTALL_PREFIX}/ctlscript.sh stop"
    echo "   sudo rm -f ${INSTALL_PREFIX}/php"
    echo "   sudo mv ${OLD_SYMLINK} ${INSTALL_PREFIX}/php"
    echo "   sudo ${INSTALL_PREFIX}/ctlscript.sh start"
fi
echo ""

# Cleanup build directory
echo "Cleaning up build directory..."
cd /
rm -rf "${BUILD_DIR}"

echo ""
echo "Build script completed successfully!"
echo ""
echo "IMPORTANT: Check logs after restart:"
echo "  - Apache: tail -f ${INSTALL_PREFIX}/apache/logs/error_log"
echo "  - PHP-FPM: tail -f ${VERSIONED_INSTALL_DIR}/var/log/php-fpm.log"
echo ""
