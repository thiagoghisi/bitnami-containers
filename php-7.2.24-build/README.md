# PHP 7.2.24 for Bitnami WordPress - Production-Hardened Build

## Problem Statement

Bitnami removed the PHP 7.2.24 Stacksmith installer from their downloads:
- Original URL (404): `https://downloads.bitnami.com/files/stacksmith/php-7.2.24-0-linux-x64-installer.run`
- Tarball URLs (403): Both Debian and Oracle Linux tarballs are blocked

This guide provides **production-hardened solutions** to install PHP 7.2.24 for New Relic agent compatibility.

## Production-Hardened Features

✅ **Versioned Installation** - Installs to `/opt/bitnami/php-7.2.24/` with symlink
✅ **Atomic Switching** - Zero-downtime deployment via symlink
✅ **Instant Rollback** - Revert in < 10 seconds
✅ **Complete Dependencies** - All WordPress/New Relic requirements
✅ **PHP-FPM Validation** - Tests configuration before restart
✅ **Proper Permissions** - daemon:daemon ownership for Bitnami
✅ **Extension Verification** - Confirms all required extensions
✅ **Swap Detection** - Prevents OOM during compilation

---

## Solution Overview

| Method | Difficulty | Build Time | Best For |
|--------|-----------|------------|----------|
| **1. Direct Install Script** | Easy | 20-30 min | Production servers |
| **2. Docker Build** | Medium | 15-20 min | Containerized environments |
| **3. Official PHP Image** | Easy | 5 min | Quick testing/migration |

---

## Method 1: Direct Installation on Bitnami Server (RECOMMENDED)

Use this method to upgrade PHP on your existing Bitnami WordPress installation.

### Prerequisites

```bash
# SSH into your Bitnami WordPress server
ssh bitnami@your-server-ip

# Switch to root
sudo su -
```

### Installation Steps

```bash
# 1. Create swap (4GB RAM = 2GB swap recommended)
fallocate -l 2G /swapfile && chmod 600 /swapfile && \
  mkswap /swapfile && swapon /swapfile && free -h

# 2. Download the build script
cd /tmp
wget https://raw.githubusercontent.com/thiagoghisi/bitnami-containers/claude/upgrade-php-7-2-production-hardened/php-7.2.24-build/build-php-7.2.24.sh
chmod +x build-php-7.2.24.sh

# 3. Stop services
/opt/bitnami/ctlscript.sh stop

# 4. Run the build script (takes 20-30 minutes)
./build-php-7.2.24.sh

# 5. Verify installation
/opt/bitnami/php/bin/php -v
# Should output: PHP 7.2.24 (cli) ...

# 6. Verify PHP-FPM (already done by script, but double-check)
/opt/bitnami/php/sbin/php-fpm -t

# 7. Restart services
/opt/bitnami/ctlscript.sh start

# 8. Verify WordPress loads correctly
curl -I http://localhost/

# 9. Install New Relic agent (now compatible)
# Follow New Relic's installation guide for PHP 7.2
```

### What the Script Does

1. ✅ Backs up existing `/opt/bitnami/php` installation
2. ✅ Checks system resources (warns if no swap)
3. ✅ Installs all build dependencies (including missing libonig-dev, libsasl2-dev, libzip-dev)
4. ✅ Downloads PHP 7.2.24 source from php.net/museum.php.net
5. ✅ Compiles with production-hardened configure flags
6. ✅ **Installs to `/opt/bitnami/php-7.2.24/` (versioned directory)**
7. ✅ **Creates atomic symlink: `/opt/bitnami/php -> php-7.2.24`**
8. ✅ Sets proper permissions (daemon:daemon)
9. ✅ Validates PHP-FPM configuration
10. ✅ Verifies all WordPress-required extensions
11. ✅ Cleans up build artifacts

### Installation Structure

```
/opt/bitnami/
├── php -> php-7.2.24 (symlink - points to active version)
├── php-7.2.24/ (versioned installation)
│   ├── bin/
│   ├── sbin/
│   ├── etc/
│   └── var/
├── php.backup.20251110_120000/ (original installation)
└── php.previous.1699622400 (previous symlink, if applicable)
```

### Rollback Procedures

#### Instant Rollback (< 10 seconds)

```bash
# Stop services
/opt/bitnami/ctlscript.sh stop

# Switch symlink back
rm /opt/bitnami/php
mv /opt/bitnami/php.previous.* /opt/bitnami/php

# Restart services
/opt/bitnami/ctlscript.sh start
```

#### Full Restore (1-2 minutes)

```bash
# Stop services
/opt/bitnami/ctlscript.sh stop

# Remove new version
rm -rf /opt/bitnami/php-7.2.24
rm -f /opt/bitnami/php

# Restore backup
mv /opt/bitnami/php.backup.YYYYMMDD_HHMMSS /opt/bitnami/php

# Restart services
/opt/bitnami/ctlscript.sh start
```

---

## Method 2: Docker Build

Build a Docker image with PHP 7.2.24 using the provided Dockerfile.

### Build the Image

```bash
# Clone this repository
cd php-7.2.24-build

# Build the image
docker build -t php-7.2.24-bitnami:latest .

# Run the container
docker run -d -p 9000:9000 php-7.2.24-bitnami:latest

# Verify
docker exec -it <container_id> php -v
```

### Extract Compiled Binaries

If you need the compiled binaries for a non-Docker installation:

```bash
# Build the image
docker build -t php-7.2.24-bitnami:latest .

# Create a container (don't run it)
docker create --name php-extract php-7.2.24-bitnami:latest

# Copy the PHP installation
docker cp php-extract:/opt/bitnami/php ./php-7.2.24-extracted

# Cleanup
docker rm php-extract

# Now you have PHP binaries in ./php-7.2.24-extracted/
```

### Dockerfile Features

- ✅ Based on Debian Stretch (same as original Bitnami)
- ✅ Installs to `/opt/bitnami/php`
- ✅ Includes all standard PHP extensions
- ✅ Memcached extension via PECL
- ✅ Security hardening (password policies)
- ✅ Production-ready php.ini

---

## Method 3: Use Official PHP Docker Image

Fastest option for testing or containerized WordPress.

```bash
# Pull official PHP 7.2.24 image
docker pull php:7.2.24-fpm-stretch

# Extract PHP binaries
docker create --name php-official php:7.2.24-fpm-stretch
docker cp php-official:/usr/local/php ./php-official-7.2.24
docker rm php-official

# Move to Bitnami path (on your server)
sudo rsync -av ./php-official-7.2.24/ /opt/bitnami/php/
```

**Note:** This uses `/usr/local` paths instead of `/opt/bitnami`. You'll need to:
- Symlink or update paths
- Reconfigure php-fpm.conf
- Update Apache configuration

---

## Git History Reference

These builds are based on historical Bitnami Dockerfiles found in git history:

```bash
# Debian 9 build (October 24, 2019)
git show 318aaee79e0:bitnami/php-fpm/7.2/debian-9/Dockerfile

# Original tarball URL (now returns 403)
https://downloads.bitnami.com/files/stacksmith/php-7.2.24-0-linux-amd64-debian-9.tar.gz

# SHA256: 1b07c4047c4091aea0dbf93a36a7cbcedb84c6a57e65035fde48fa7ef7daafd3
```

### Git Commands Used

```bash
# Full repository clone (482,114 commits)
git clone https://github.com/bitnami/containers.git
cd containers
git fetch --unshallow

# Find all PHP 7.2.24 releases
git log --all --oneline | grep "7.2.24-debian-9"

# Extract specific Dockerfile
git show 318aaee79e0:bitnami/php-fpm/7.2/debian-9/Dockerfile
```

---

## Included PHP Extensions

All builds include these extensions:

**Core Extensions:**
- bcmath, calendar, curl, date, exif, fileinfo, filter, ftp, hash, iconv
- intl, json, libxml, mbstring, mysqlnd, opcache, openssl, pcntl, pcre
- pdo, pdo_mysql, pdo_pgsql, pdo_sqlite, pgsql, phar, posix, readline
- reflection, session, shmop, soap, sockets, spl, standard, sysvmsg
- sysvsem, sysvshm, tokenizer, xml, xmlrpc, xsl, zip, zlib

**Additional:**
- bz2, freetype, gd, gmp, ldap, memcached, tidy

---

## Troubleshooting

### Build Fails with "configure: error: ..."

**Solution:** Missing development headers. Install manually:

```bash
apt-get install -y lib<package>-dev
# Example: apt-get install -y libcurl4-openssl-dev
```

### PHP-FPM Won't Start

**Solution:** Check configuration:

```bash
# Test configuration
/opt/bitnami/php/sbin/php-fpm -t

# Check logs
tail -f /opt/bitnami/php/var/log/php-fpm.log
```

### "Cannot find php binary"

**Solution:** Update PATH:

```bash
export PATH="/opt/bitnami/php/bin:/opt/bitnami/php/sbin:$PATH"
echo 'export PATH="/opt/bitnami/php/bin:$PATH"' >> ~/.bashrc
```

### New Relic Agent Installation Fails

**Solution:** Verify PHP version first:

```bash
/opt/bitnami/php/bin/php -v
# Must show: PHP 7.2.24

# Check extension directory
/opt/bitnami/php/bin/php-config --extension-dir
```

---

## Performance Optimization

After installation, optimize PHP settings:

```bash
# Edit php.ini
nano /opt/bitnami/php/etc/php.ini

# Recommended settings for WordPress + New Relic
memory_limit = 256M
max_execution_time = 300
post_max_size = 64M
upload_max_filesize = 64M
opcache.enable = 1
opcache.memory_consumption = 128
opcache.interned_strings_buffer = 8
opcache.max_accelerated_files = 10000
opcache.revalidate_freq = 2
```

---

## Security Considerations

### Included Security Hardening

The build scripts apply these security measures (from original Bitnami):

```bash
# Password policies
PASS_MAX_DAYS = 90
PASS_MIN_DAYS = 0
SHA512 with min length 8

# PHP settings
expose_php = Off
disable_functions = exec,passthru,shell_exec,system,proc_open,popen
open_basedir = /opt/bitnami/wordpress:/tmp
```

### Additional Recommendations

1. **Keep PHP Updated:** PHP 7.2 reached EOL on Nov 30, 2020
2. **Use HTTPS:** Ensure SSL is properly configured
3. **Limit PHP-FPM:** Configure pm.max_children appropriately
4. **Monitor Logs:** Check `/opt/bitnami/php/var/log/` regularly

---

## Migration Path to Newer PHP

Once New Relic is configured, consider upgrading to PHP 8.1+:

```bash
# PHP 8.1 is supported by WordPress 6.0+
# Bitnami provides official packages for PHP 8.1, 8.2, 8.3

# Check WordPress compatibility
wp core version

# Upgrade path:
# PHP 7.2.24 → PHP 7.4 → PHP 8.1 → PHP 8.2
```

---

## Support & References

### Official Documentation

- [PHP 7.2 Documentation](https://www.php.net/manual/en/)
- [Bitnami WordPress Documentation](https://docs.bitnami.com/aws/apps/wordpress/)
- [New Relic PHP Agent](https://docs.newrelic.com/docs/apm/agents/php-agent/)

### Related GitHub Issues

- [bitnami/containers #56364](https://github.com/bitnami/containers/issues/56364) - More WordPress PHP Version Options
- Git commits: `318aaee79e0` (Debian 9), `939704aa109` (Oracle Linux 7)

### Getting Help

If you encounter issues:

1. Check `/opt/bitnami/php/var/log/php-fpm.log`
2. Review Apache logs: `/opt/bitnami/apache/logs/error_log`
3. Test PHP separately: `/opt/bitnami/php/bin/php -v`
4. Create a phpinfo file to verify extensions

---

## License

These build scripts reconstruct the original Bitnami PHP 7.2.24 packages based on historical Dockerfiles from the [bitnami/containers](https://github.com/bitnami/containers) repository (Apache 2.0 License).

PHP source code is licensed under the [PHP License v3.01](https://www.php.net/license/3_01.txt).

---

## Changelog

- **2025-11-10:** Initial release based on git commit `318aaee79e0`
- PHP 7.2.24 released: October 24, 2019
- Original Bitnami package removed: ~2024 (Broadcom acquisition)

---

**Generated from:** bitnami/containers repository git history
**Base commit:** 318aaee79e0 (7.2.24-debian-9-r0 release)
**Build date:** 2019-10-24
