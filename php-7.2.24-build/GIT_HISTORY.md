# PHP 7.2.24 - Git History Documentation

## Discovery Process

### Repository Information
- **Repo:** https://github.com/bitnami/containers
- **Total commits:** 482,114
- **Method:** Full git history unshallow

### Search Commands Used

```bash
# Unshallow repository
git fetch --unshallow

# Find PHP 7.2.24 references
git log --all -S"7.2.24" --oneline

# Locate Dockerfiles
git log --all --oneline | grep "7.2.24-debian-9"
git log --all --oneline | grep "7.2.24-ol-7"
```

---

## PHP 7.2.24 Releases Found

### Debian 9 (Stretch)

**First Release:**
- **Commit:** `318aaee79e0`
- **Tag:** 7.2.24-debian-9-r0
- **Date:** October 24, 2019
- **Author:** Bitnami Bot <containers-bot@bitnami.com>

**Total Revisions:** r0 through r27 (28 releases)
**Last Update:** November 21, 2019 (r27)

**Tarball URL:**
```
https://downloads.bitnami.com/files/stacksmith/php-7.2.24-0-linux-amd64-debian-9.tar.gz
SHA256: 1b07c4047c4091aea0dbf93a36a7cbcedb84c6a57e65035fde48fa7ef7daafd3
Status: ❌ 403 Forbidden (removed by Bitnami)
```

### Oracle Linux 7

**First Release:**
- **Commit:** `939704aa109`
- **Tag:** 7.2.24-ol-7-r0
- **Date:** October 24, 2019

**Tarball URL:**
```
https://downloads.bitnami.com/files/stacksmith/php-7.2.24-0-linux-x86_64-ol-7.tar.gz
SHA256: 03e0363d640044e2810d88267bd345a51214d0d38a6bed9d00f0150f31856267
Status: ❌ 403 Forbidden (removed by Bitnami)
```

---

## PHP 7.2 Version Timeline

```
Sept 26, 2019  → PHP 7.2.23 (commit 9f6ada6f90e)
Oct 24, 2019   → PHP 7.2.24 (commit 318aaee79e0) ← TARGET VERSION
Nov 21, 2019   → PHP 7.2.25 (commit d32f1758bfa)
Dec 18, 2019   → PHP 7.2.26 (commit fdbfbf078fc)
```

---

## Original Dockerfile (Debian 9)

**Full commit:** `318aaee79e0`

```dockerfile
FROM bitnami/minideb:stretch
LABEL maintainer "Bitnami <containers@bitnami.com>"

# Install required system packages and dependencies
RUN install_packages ca-certificates libbz2-1.0 libc6 libcomerr2 libcurl3 libffi6 \
    libfreetype6 libgcc1 libgcrypt20 libgmp10 libgnutls30 libgpg-error0 libgssapi-krb5-2 \
    libhogweed4 libicu57 libidn11 libidn2-0 libjpeg62-turbo libk5crypto3 libkeyutils1 \
    libkrb5-3 libkrb5support0 libldap-2.4-2 liblzma5 libmemcached11 libmemcachedutil2 \
    libncurses5 libnettle6 libnghttp2-14 libp11-kit0 libpng16-16 libpq5 libpsl5 \
    libreadline7 librtmp1 libsasl2-2 libsqlite3-dev libssh2-1 libssl-dev libssl1.0.2 \
    libssl1.1 libstdc++6 libsybdb5 libtasn1-6 libtidy5 libtinfo5 libunistring0 libxml2 \
    libxslt1.1 wget zlib1g

RUN wget -nc -P /tmp/bitnami/pkg/cache/ \
    https://downloads.bitnami.com/files/stacksmith/php-7.2.24-0-linux-amd64-debian-9.tar.gz && \
    echo "1b07c4047c4091aea0dbf93a36a7cbcedb84c6a57e65035fde48fa7ef7daafd3  \
    /tmp/bitnami/pkg/cache/php-7.2.24-0-linux-amd64-debian-9.tar.gz" | sha256sum -c - && \
    tar -zxf /tmp/bitnami/pkg/cache/php-7.2.24-0-linux-amd64-debian-9.tar.gz \
    -P --transform 's|^[^/]*/files|/opt/bitnami|' --wildcards '*/files' && \
    rm -rf /tmp/bitnami/pkg/cache/php-7.2.24-0-linux-amd64-debian-9.tar.gz

RUN sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS    90/' /etc/login.defs && \
    sed -i 's/^PASS_MIN_DAYS.*/PASS_MIN_DAYS    0/' /etc/login.defs && \
    sed -i 's/sha512/sha512 minlen=8/' /etc/pam.d/common-password

ENV BITNAMI_APP_NAME="php-fpm" \
    BITNAMI_IMAGE_VERSION="7.2.24-debian-9-r0" \
    PATH="/opt/bitnami/php/bin:/opt/bitnami/php/sbin:$PATH"

EXPOSE 9000
WORKDIR /app
CMD [ "php-fpm", "-F", "--pid", "/opt/bitnami/php/tmp/php-fpm.pid", \
      "-y", "/opt/bitnami/php/etc/php-fpm.conf" ]
```

---

## Key Findings

### ✅ What We Found
1. Complete Dockerfiles for PHP 7.2.24 (Debian 9 and Oracle Linux 7)
2. Exact tarball URLs and SHA256 checksums
3. Full dependency list for runtime and build
4. Configuration paths and environment variables
5. Security hardening steps applied by Bitnami

### ❌ What's Missing
1. The actual `.tar.gz` tarballs (403 Forbidden)
2. The `.run` installer format (never existed for standalone PHP)
3. Any WordPress Dockerfiles using PHP 7.2.24 specifically

### 🔍 Important Notes
- **No `.run` installer:** Only `.tar.gz` tarballs were provided for PHP-FPM
- **Stacksmith shutdown:** Bitnami retired Stacksmith, removing all legacy packages
- **Broadcom acquisition:** VMware/Broadcom transition led to CDN purge
- **WordPress used PHP 7.3:** At the time of PHP 7.2.24 release, WordPress images used PHP 7.3.13

---

## Reproduction Steps

### Extract Dockerfile from Git

```bash
# Clone repository
git clone https://github.com/bitnami/containers.git
cd containers

# Fetch full history
git fetch --unshallow

# View Dockerfile
git show 318aaee79e0:bitnami/php-fpm/7.2/debian-9/Dockerfile

# Save to file
git show 318aaee79e0:bitnami/php-fpm/7.2/debian-9/Dockerfile > original-dockerfile.txt
```

### Search for All PHP 7.2.24 Commits

```bash
# List all Debian 9 releases
git log --all --oneline | grep "7.2.24-debian-9"

# List all Oracle Linux releases
git log --all --oneline | grep "7.2.24-ol-7"

# Find first release (r0)
git log --all --oneline | grep "7.2.24-debian-9-r0"
# Output: 318aaee79e0 7.2.24-debian-9-r0 release
```

### Verify Tarball Availability

```bash
# Check Debian tarball
curl -I https://downloads.bitnami.com/files/stacksmith/php-7.2.24-0-linux-amd64-debian-9.tar.gz
# Returns: HTTP/2 403 Forbidden

# Check Oracle Linux tarball
curl -I https://downloads.bitnami.com/files/stacksmith/php-7.2.24-0-linux-x86_64-ol-7.tar.gz
# Returns: HTTP/2 403 Forbidden
```

---

## Related Git Commits

```bash
# PHP 7.2.23 (previous version)
9f6ada6f90e  2019-09-26  7.2.23-debian-9-r0 release

# PHP 7.2.24 (target version)
318aaee79e0  2019-10-24  7.2.24-debian-9-r0 release
939704aa109  2019-10-24  7.2.24-ol-7-r0 release

# PHP 7.2.25 (next version)
d32f1758bfa  2019-11-21  7.2.25-debian-9-r0 release
bdfd0cc5248  2019-11-21  7.2.25-ol-7-r0 release
```

---

## References

### Official Links
- **Bitnami Containers Repo:** https://github.com/bitnami/containers
- **Original Issue:** https://github.com/bitnami/containers/issues/56364
- **PHP 7.2.24 Release:** https://www.php.net/releases/7_2_24.php
- **PHP Museum:** https://museum.php.net/php7/

### Archived Repositories
- **bitnami-docker-php-fpm:** https://github.com/bitnami/bitnami-docker-php-fpm (archived)
- **Last active:** ~2020-2021 before migration to containers repo

---

## Lessons Learned

1. **Git history is valuable:** Full commit history preserved exact build configurations
2. **CDN files are ephemeral:** Downloaded tarballs are not guaranteed to persist
3. **Always document SHA256 hashes:** Enables verification if files surface elsewhere
4. **Source builds are reliable:** PHP source code remains available from php.net/museum

---

## Alternative PHP Sources

If official PHP downloads fail, try these mirrors:

```bash
# Primary source
https://www.php.net/distributions/php-7.2.24.tar.xz

# Museum (legacy versions)
https://museum.php.net/php7/php-7.2.24.tar.xz

# GitHub mirror
https://github.com/php/php-src/archive/refs/tags/php-7.2.24.tar.gz
```

---

**Document generated:** November 10, 2025
**Based on commit:** 318aaee79e0
**Repository snapshot:** 482,114 commits
