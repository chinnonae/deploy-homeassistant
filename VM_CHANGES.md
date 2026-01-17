# VM Changes Log

This file tracks all changes made directly on the VM (ha.c3n.one) that are outside of this project's codebase.

## Format
```
### YYYY-MM-DD - Description
**Reason**: Why the change was needed
**Commands**:
```bash
command here
```
**Notes**: Any additional context
```

---

## Changes

### 2026-01-17 - Initial VM Setup
**Reason**: Prepare VM for Home Assistant deployment
**Commands**:
```bash
# Create deployment directory
mkdir -p /opt/homeassistant
```
**Notes**: 
- VM: ha.c3n.one (192.168.234.25)
- User: root
- Docker already installed (version 28.4.0)
- Debian Linux with kernel 6.12.41

### 2026-01-17 - Install rsync
**Reason**: Required for deployment script to synchronize files from local to VM
**Commands**:
```bash
apt update && apt install -y rsync
```
**Notes**: 
- Installed version: 3.4.1+ds1-5+deb13u1
- Used by scripts/manage.sh for file deployment

### 2026-01-17 - Enable NTP Time Synchronization
**Reason**: VM clock was not synchronized, which could cause issues with TLS certificates and log timestamps
**Commands**:
```bash
apt install -y systemd-timesyncd
# Service was automatically enabled during installation
```
**Notes**: 
- Installed version: 257.9-1~deb13u1
- Also upgraded systemd and related packages to 257.9-1~deb13u1
- NTP service is now active and system clock synchronized
- Timezone: Asia/Bangkok (+07)
