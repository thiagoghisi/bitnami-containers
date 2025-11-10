# PHP 7.2.24 Quick Start Guide (Production-Hardened)

## TL;DR - Fastest Installation

```bash
# On your Bitnami WordPress server (as root)
# Step 1: Create swap (4GB RAM needs 2GB swap)
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && \
  sudo mkswap /swapfile && sudo swapon /swapfile && free -h

# Step 2: Download and run build script
cd /tmp
wget https://raw.githubusercontent.com/thiagoghisi/bitnami-containers/claude/upgrade-php-7-2-production-hardened/php-7.2.24-build/build-php-7.2.24.sh
chmod +x build-php-7.2.24.sh
sudo /opt/bitnami/ctlscript.sh stop
sudo ./build-php-7.2.24.sh
sudo /opt/bitnami/ctlscript.sh start
```

**Build time:** 20-30 minutes
**Success indicator:** `/opt/bitnami/php/bin/php -v` shows PHP 7.2.24
**Installation:** `/opt/bitnami/php-7.2.24/` (versioned directory)
**Active symlink:** `/opt/bitnami/php -> php-7.2.24`

---

## Why This Exists

Bitnami removed PHP 7.2.24 installer:
- ❌ `php-7.2.24-0-linux-x64-installer.run` → 404 Not Found
- ❌ `php-7.2.24-0-linux-amd64-debian-9.tar.gz` → 403 Forbidden

✅ **This builds PHP 7.2.24 from source** using the exact configuration from Bitnami's git history.

---

## What Gets Installed

- **Location:** `/opt/bitnami/php`
- **Version:** PHP 7.2.24 (released Oct 24, 2019)
- **Extensions:** All standard extensions + memcached
- **Compatibility:** New Relic agent, WordPress 5.x+

---

## Verification

```bash
# Check version
/opt/bitnami/php/bin/php -v

# List extensions
/opt/bitnami/php/bin/php -m

# Verify New Relic compatibility
/opt/bitnami/php/bin/php --ri newrelic
```

---

## What's New in Production-Hardened Version?

✅ **Versioned installation** - PHP installs to `/opt/bitnami/php-7.2.24/`
✅ **Atomic symlink** - Zero-downtime switching via symlink
✅ **Instant rollback** - Switch back in < 10 seconds
✅ **Missing dependencies fixed** - Added libonig-dev, libsasl2-dev, libzip-dev
✅ **PHP-FPM validation** - Tests config before restart
✅ **Extension verification** - Confirms WordPress requirements
✅ **Proper permissions** - daemon:daemon ownership
✅ **Swap detection** - Warns if no swap (prevents OOM)

See `PRODUCTION_IMPROVEMENTS.md` for full details.

---

## If Something Goes Wrong

### Instant Rollback (Symlink Method - < 10 seconds)

```bash
# Stop services
sudo /opt/bitnami/ctlscript.sh stop

# Switch back to previous version
sudo rm /opt/bitnami/php
sudo mv /opt/bitnami/php.previous.* /opt/bitnami/php

# Start services
sudo /opt/bitnami/ctlscript.sh start
```

### Full Restore (Backup Method - 1-2 minutes)

```bash
# Stop services
sudo /opt/bitnami/ctlscript.sh stop

# Restore from backup
sudo rm -rf /opt/bitnami/php
sudo mv /opt/bitnami/php.backup.* /opt/bitnami/php

# Start services
sudo /opt/bitnami/ctlscript.sh start
```

---

## Files in This Directory

| File | Purpose |
|------|---------|
| `Dockerfile` | Docker build for containerized PHP 7.2.24 |
| `build-php-7.2.24.sh` | Direct installation script for Bitnami servers |
| `README.md` | Complete documentation with 3 installation methods |
| `QUICKSTART.md` | This file - minimal instructions |

---

## Next Steps After Installation

1. **Install New Relic:**
   ```bash
   # Follow New Relic's PHP agent installation guide
   newrelic-install install
   ```

2. **Verify WordPress:**
   ```bash
   # Check WordPress admin → Tools → Site Health
   # PHP version should show 7.2.24
   ```

3. **Monitor Performance:**
   ```bash
   # Check PHP-FPM status
   tail -f /opt/bitnami/php/var/log/php-fpm.log
   ```

---

## Alternative: Docker Build

```bash
# Build container with PHP 7.2.24
cd php-7.2.24-build
docker build -t php-7.2.24:latest .
docker run -d -p 9000:9000 php-7.2.24:latest
```

---

## Support

**Full documentation:** See `README.md`
**Git reference:** Commit `318aaee79e0` from bitnami/containers
**Original tarball SHA256:** `1b07c4047c4091aea0dbf93a36a7cbcedb84c6a57e65035fde48fa7ef7daafd3`

---

**Questions?** Check the troubleshooting section in README.md
