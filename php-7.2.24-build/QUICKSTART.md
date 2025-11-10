# PHP 7.2.24 Quick Start Guide

## TL;DR - Fastest Installation

```bash
# On your Bitnami WordPress server (as root)
cd /tmp
wget https://raw.githubusercontent.com/YOUR_REPO/php-7.2.24-build/build-php-7.2.24.sh
chmod +x build-php-7.2.24.sh
/opt/bitnami/ctlscript.sh stop
./build-php-7.2.24.sh
/opt/bitnami/ctlscript.sh start
```

**Build time:** 20-30 minutes
**Success indicator:** `/opt/bitnami/php/bin/php -v` shows PHP 7.2.24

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

## If Something Goes Wrong

```bash
# Restore backup
/opt/bitnami/ctlscript.sh stop
rm -rf /opt/bitnami/php
mv /opt/bitnami/php.backup.* /opt/bitnami/php
/opt/bitnami/ctlscript.sh start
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
