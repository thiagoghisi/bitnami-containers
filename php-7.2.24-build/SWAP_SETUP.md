# Swap Setup for PHP Compilation

## Why You Need Swap

PHP compilation uses significant memory during the `make -j` parallel build phase. For a 4GB RAM instance building with 4 CPU cores, peak memory usage can reach 2-3GB.

**Without swap:**
- Risk of OOM (Out Of Memory) killer terminating the build
- Compilation may fail randomly at 50-80% completion
- System may become unresponsive

**With swap:**
- Build completes reliably
- System remains stable under memory pressure
- Temporary - can be removed after build

---

## Quick Setup (2GB Swap for 4GB RAM)

### One-Liner Command

```bash
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile && free -h
```

### Step-by-Step (Same Result)

```bash
# 1. Create 2GB swap file
sudo fallocate -l 2G /swapfile

# 2. Secure permissions (required for swap)
sudo chmod 600 /swapfile

# 3. Format as swap
sudo mkswap /swapfile

# 4. Activate swap
sudo swapon /swapfile

# 5. Verify
free -h
```

**Expected output:**
```
              total        used        free      shared  buff/cache   available
Mem:           3.9G        1.2G        1.8G         12M        900M        2.5G
Swap:          2.0G          0B        2.0G    ← Should show 2.0G here
```

---

## Swap Size Recommendations

| Instance RAM | Recommended Swap | Reasoning |
|--------------|------------------|-----------|
| 1 GB | 2 GB | 200% of RAM for safety |
| 2 GB | 2 GB | 100% of RAM |
| 4 GB | 2 GB | 50% of RAM (your case) |
| 8 GB | 2 GB | Minimum for build |
| 16 GB+ | 1 GB or none | Plenty of RAM |

---

## Make Swap Permanent (Optional)

By default, swap is lost on reboot. To make permanent:

```bash
# Add to /etc/fstab
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

# Verify fstab entry
tail -1 /etc/fstab
```

**When to make permanent:**
- Running other memory-intensive tasks regularly
- Instance frequently approaches memory limits
- Want safety margin for future operations

**When to keep temporary:**
- Only needed for this one-time PHP build
- Prefer to maximize RAM availability
- Using SSD and want to minimize writes

---

## Remove Swap After Build (Optional)

If you only needed swap for compilation:

```bash
# 1. Deactivate swap
sudo swapoff /swapfile

# 2. Remove swap file
sudo rm /swapfile

# 3. Remove from fstab (if you made it permanent)
sudo sed -i '/\/swapfile/d' /etc/fstab

# 4. Verify
free -h
# Swap line should show 0B
```

---

## Check Current Swap Status

```bash
# Quick check
free -h

# Detailed info
swapon --show

# View swap usage during build
watch -n 2 free -h
# Press Ctrl+C to stop
```

---

## Troubleshooting

### Error: "fallocate: fallocate failed: Operation not supported"

**Cause:** Filesystem doesn't support fallocate (OpenVZ containers, some cloud providers)

**Solution:** Use `dd` instead:
```bash
sudo dd if=/dev/zero of=/swapfile bs=1M count=2048 status=progress
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

### Error: "swapon: /swapfile: insecure permissions 0644"

**Cause:** Swap file permissions too open

**Solution:**
```bash
sudo chmod 600 /swapfile
sudo swapon /swapfile
```

### Error: "swapon: /swapfile: swapon failed: Device or resource busy"

**Cause:** Swap already active

**Solution:**
```bash
# Check active swap
swapon --show

# If /swapfile is listed, it's already on - you're good!
free -h
```

### Compilation Still Fails with OOM

**Possible causes:**
1. **Swap too small** - Increase to 4GB:
   ```bash
   sudo swapoff /swapfile
   sudo rm /swapfile
   sudo fallocate -l 4G /swapfile
   sudo chmod 600 /swapfile
   sudo mkswap /swapfile
   sudo swapon /swapfile
   ```

2. **Too many parallel jobs** - Reduce cores:
   ```bash
   # In build script, change:
   make -j $(nproc)
   # To:
   make -j 2  # Use only 2 cores
   ```

3. **Other processes consuming RAM** - Stop services:
   ```bash
   sudo /opt/bitnami/ctlscript.sh stop
   # Run build
   sudo /opt/bitnami/ctlscript.sh start
   ```

---

## Performance Impact

### SSD vs HDD

| Storage Type | Swap Performance | Recommendation |
|--------------|------------------|----------------|
| NVMe SSD | Excellent | 2GB swap, no concerns |
| SATA SSD | Good | 2GB swap, minimal impact |
| HDD | Slow | 2GB swap, expect slower build |
| Network (EBS gp3) | Good | 2GB swap, fine for one-time build |

### Swappiness Setting

**Swappiness** controls how aggressively Linux swaps to disk (0-100):
- `0` = Avoid swap unless absolutely necessary
- `60` = Default (balanced)
- `100` = Swap aggressively

**For PHP build (temporary):**
```bash
# Set swappiness to 10 (prefer RAM)
sudo sysctl vm.swappiness=10

# Check current value
cat /proc/sys/vm/swappiness
```

**Reset after build:**
```bash
sudo sysctl vm.swappiness=60
```

---

## Alternative: Use Smaller Instance for Build

If you don't want swap on production instance:

### Option 1: Build on Larger Instance

```bash
# 1. Launch t3.large (8GB RAM) temporarily
# 2. Run build script
# 3. Package compiled PHP:
cd /opt/bitnami
tar -czf php-7.2.24.tar.gz php-7.2.24/

# 4. Copy to production:
scp php-7.2.24.tar.gz bitnami@production:/tmp/

# 5. On production:
cd /opt/bitnami
sudo tar -xzf /tmp/php-7.2.24.tar.gz
sudo ln -sfn /opt/bitnami/php-7.2.24 /opt/bitnami/php

# 6. Terminate build instance
```

### Option 2: Use Build Server

```bash
# Build once on dedicated build server
# Distribute to all production instances
# No swap needed on production
```

---

## Quick Reference Card

```bash
# CREATE SWAP (2GB)
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && \
  sudo mkswap /swapfile && sudo swapon /swapfile

# VERIFY SWAP
free -h

# MAKE PERMANENT
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

# REMOVE SWAP
sudo swapoff /swapfile && sudo rm /swapfile

# CHECK USAGE DURING BUILD
watch -n 2 free -h
```

---

## Summary

For your **4GB RAM instance** building PHP 7.2.24:

1. **Before build:** Create 2GB swap (5 minutes)
2. **During build:** Monitor with `watch -n 2 free -h`
3. **After build:** Optionally remove swap
4. **Result:** Reliable compilation, no OOM risk

**Total time:** < 5 minutes setup + 20-30 minutes build

---

**Recommendation:** Always create swap before building PHP from source on instances with < 8GB RAM.

---

**Generated:** 2025-11-10
**For:** PHP 7.2.24 Build on 4GB RAM instance
