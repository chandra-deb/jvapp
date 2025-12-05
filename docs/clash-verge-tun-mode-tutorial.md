# Complete Guide: Enabling TUN Mode in Clash Verge on Fedora Linux

## Table of Contents
1. [What is TUN Mode?](#what-is-tun-mode)
2. [Why TUN Mode is Needed](#why-tun-mode-is-needed)
3. [Prerequisites and System Requirements](#prerequisites-and-system-requirements)
4. [Step-by-Step Setup Guide](#step-by-step-setup-guide)
5. [Troubleshooting](#troubleshooting)
6. [Technical Deep Dive](#technical-deep-dive)

---

## What is TUN Mode?

### The Basics

**TUN (Network TUNnel)** is a virtual network device that operates at **Layer 3 (Network Layer)** of the OSI model. It simulates a network interface that handles IP packets.

Think of it like this:
- **Without TUN**: Your proxy (Clash) only handles traffic from applications that are explicitly configured to use it (via HTTP/SOCKS proxy settings)
- **With TUN**: Clash creates a virtual network interface that captures ALL network traffic from your system, regardless of whether individual apps support proxy settings

### How TUN Works (Simplified)

```
┌─────────────────────────────────────────────────────────────────┐
│                        Your Computer                            │
│                                                                 │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐                  │
│  │  Browser │    │  Flutter │    │  Terminal│   (Applications) │
│  └────┬─────┘    └────┬─────┘    └────┬─────┘                  │
│       │               │               │                         │
│       └───────────────┴───────────────┘                         │
│                       │                                         │
│                       ▼                                         │
│              ┌────────────────┐                                 │
│              │   TUN Device   │  ← Virtual Network Interface    │
│              │   (tun0/Meta)  │    Created by Clash Verge       │
│              └────────┬───────┘                                 │
│                       │                                         │
│                       ▼                                         │
│              ┌────────────────┐                                 │
│              │  Clash Core    │  ← Proxy/VPN Logic              │
│              └────────┬───────┘                                 │
│                       │                                         │
└───────────────────────┼─────────────────────────────────────────┘
                        │
                        ▼
                ┌───────────────┐
                │   Internet    │
                │  (via Proxy)  │
                └───────────────┘
```

### TUN vs TAP

| Feature | TUN | TAP |
|---------|-----|-----|
| OSI Layer | Layer 3 (Network) | Layer 2 (Data Link) |
| Handles | IP Packets | Ethernet Frames |
| Use Case | VPN, Proxy routing | Network bridging, VM networking |
| Overhead | Lower | Higher |

Clash Verge uses **TUN** because it only needs to route IP traffic, not full Ethernet frames.

---

## Why TUN Mode is Needed

### Problem 1: Applications That Don't Support Proxy Settings

Many applications don't have built-in proxy configuration:
- Android emulators (like Genymotion)
- Some command-line tools
- Games
- System services

**Without TUN**: These apps connect directly to the internet, bypassing your proxy.

**With TUN**: ALL traffic goes through the TUN interface → Clash → Proxy, regardless of app settings.

### Problem 2: DNS Leaks

Without TUN mode:
- Apps might use system DNS directly
- DNS queries bypass the proxy
- Your real location/identity can leak

With TUN mode:
- DNS queries are also routed through the TUN interface
- Clash handles DNS resolution through the proxy
- No DNS leaks

### Problem 3: Your Specific Use Case (Genymotion + VPN)

```
┌─────────────────────────────────────────────────────────────────┐
│                      Fedora Host                                │
│                                                                 │
│   ┌─────────────────────────────────────────────────────────┐  │
│   │              Genymotion (Android VM)                     │  │
│   │                                                          │  │
│   │    ┌──────────────┐                                      │  │
│   │    │ Flutter App  │ ← Needs to access Supabase          │  │
│   │    └──────┬───────┘                                      │  │
│   │           │                                              │  │
│   └───────────┼──────────────────────────────────────────────┘  │
│               │                                                  │
│               ▼                                                  │
│      ┌────────────────┐                                         │
│      │   TUN Device   │ ← Captures Genymotion's traffic         │
│      └────────┬───────┘                                         │
│               │                                                  │
│               ▼                                                  │
│      ┌────────────────┐                                         │
│      │  Clash Verge   │ ← Routes through VPN/Proxy              │
│      └────────┬───────┘                                         │
│               │                                                  │
└───────────────┼──────────────────────────────────────────────────┘
                │
                ▼
        ┌───────────────┐
        │ VPN/Proxy     │
        │ Server        │
        └───────────────┘
```

Without TUN mode, Genymotion's network traffic would bypass Clash entirely.

---

## Prerequisites and System Requirements

### 1. TUN Kernel Module

The Linux kernel must have TUN support. Check:

```bash
lsmod | grep tun
```

**What this command does:**
- `lsmod` - Lists all currently loaded kernel modules
- `grep tun` - Filters for the TUN module

**Expected output:**
```
tun                    77824  2
```

If empty, the module isn't loaded. Load it:

```bash
sudo modprobe tun
```

**What this command does:**
- `modprobe` - Intelligently loads kernel modules and their dependencies
- `tun` - The TUN/TAP network driver module

### 2. TUN Device File

Check if the device exists:

```bash
ls -la /dev/net/tun
```

**What this command does:**
- `ls -la` - Lists files with detailed information (permissions, owner, etc.)
- `/dev/net/tun` - The TUN device file path

**Expected output:**
```
crw-rw-rw-. 1 root root 10, 200 Dec  5 19:03 /dev/net/tun
```

**Understanding the output:**
- `c` - Character device (reads/writes data streams)
- `rw-rw-rw-` - Read/write permissions for owner, group, and others
- `10, 200` - Major and minor device numbers (identifies the driver)

If it doesn't exist, create it:

```bash
sudo mkdir -p /dev/net
sudo mknod /dev/net/tun c 10 200
sudo chmod 666 /dev/net/tun
```

**Command breakdown:**
- `mkdir -p` - Create directory (and parents if needed)
- `mknod` - Create a special device file
  - `c` - Character device type
  - `10` - Major number (misc devices)
  - `200` - Minor number (TUN driver)
- `chmod 666` - Set read/write permissions for all users

### 3. IP Forwarding

IP forwarding allows your system to route packets between network interfaces.

Check current status:

```bash
cat /proc/sys/net/ipv4/ip_forward
```

**What this command does:**
- `/proc/sys/net/ipv4/ip_forward` - Virtual file representing kernel parameter
- Value `0` = disabled, `1` = enabled

Enable temporarily:

```bash
sudo sysctl -w net.ipv4.ip_forward=1
```

**What this command does:**
- `sysctl` - Configure kernel parameters at runtime
- `-w` - Write mode (change the value)
- `net.ipv4.ip_forward=1` - Enable IPv4 forwarding

Enable permanently (survives reboot):

```bash
echo "net.ipv4.ip_forward = 1" | sudo tee -a /etc/sysctl.d/99-ip-forward.conf
sudo sysctl -p /etc/sysctl.d/99-ip-forward.conf
```

**Command breakdown:**
- `echo "..." | sudo tee -a file` - Append text to file with sudo privileges
- `/etc/sysctl.d/99-ip-forward.conf` - Custom sysctl config file
  - `99-` prefix ensures it's loaded last (higher priority)
- `sysctl -p file` - Load settings from specified file

---

## Step-by-Step Setup Guide

### Step 1: Install Clash Verge Service

This is the **most critical step**. TUN mode requires root privileges to:
- Create network interfaces
- Modify routing tables
- Bind to privileged ports

Clash Verge solves this with a **privileged service** that runs as root.

```bash
sudo /usr/bin/clash-verge-service-install
```

**What this does:**
1. Copies the service binary to a system location
2. Creates a systemd service file at `/etc/systemd/system/clash-verge-service.service`
3. Sets up proper permissions

**Why a service instead of running Clash as root?**
- Security: Only the minimal network operations run as root
- Separation: The GUI runs as your user, service handles privileged ops
- Stability: Service can be managed independently

### Step 2: Enable and Start the Service

```bash
sudo systemctl enable --now clash-verge-service
```

**Command breakdown:**
- `systemctl` - systemd service manager
- `enable` - Start service on boot
- `--now` - Also start it immediately
- `clash-verge-service` - The service name

**Verify it's running:**

```bash
systemctl status clash-verge-service
```

**Expected output:**
```
● clash-verge-service.service - Clash Verge Service
     Loaded: loaded (/etc/systemd/system/clash-verge-service.service; enabled)
     Active: active (running) since ...
```

### Step 3: Grant Network Capabilities (Alternative/Backup Method)

Linux capabilities allow giving specific privileges without full root access:

```bash
sudo setcap cap_net_admin,cap_net_bind_service,cap_net_raw=eip /usr/bin/clash-verge
```

**Understanding Linux Capabilities:**

| Capability | Purpose |
|------------|---------|
| `cap_net_admin` | Network administration (create interfaces, modify routing) |
| `cap_net_bind_service` | Bind to ports below 1024 (like port 53 for DNS) |
| `cap_net_raw` | Use raw sockets (for certain network operations) |

**The `=eip` part:**
- `e` - Effective: Actually has the capability
- `i` - Inheritable: Child processes can inherit
- `p` - Permitted: Allowed to use the capability

### Step 4: Configure SELinux (Fedora-Specific)

Fedora uses SELinux (Security-Enhanced Linux) by default. It may block TUN operations.

**Check SELinux status:**

```bash
getenforce
```

**Possible outputs:**
- `Enforcing` - SELinux is actively blocking violations
- `Permissive` - SELinux logs violations but doesn't block
- `Disabled` - SELinux is off

**Temporarily set to permissive (for testing):**

```bash
sudo setenforce 0
```

**Warning:** This reduces security. After confirming TUN works, you should:

1. Set back to enforcing: `sudo setenforce 1`
2. Check for SELinux denials: `sudo ausearch -m avc -ts recent`
3. Create a custom policy to allow Clash operations

### Step 5: Configure Firewall

Fedora uses `firewalld`. Configure it to allow TUN traffic:

```bash
# Add TUN interface to trusted zone (no restrictions)
sudo firewall-cmd --zone=trusted --add-interface=tun0 --permanent

# Enable masquerading (NAT for outgoing traffic)
sudo firewall-cmd --add-masquerade --permanent

# Reload to apply changes
sudo firewall-cmd --reload
```

**Understanding these commands:**

**`--zone=trusted`**
- Firewalld has zones with different trust levels
- `trusted` zone allows all traffic
- `tun0` is the typical TUN interface name (Clash might use `Meta` or similar)

**`--add-masquerade`**
- Enables NAT (Network Address Translation)
- Allows your system to forward traffic from one interface to another
- Essential for routing Genymotion's traffic through the TUN

**`--permanent`**
- Makes the rule persist across reboots

### Step 6: Restart Clash Verge

Close Clash Verge completely and reopen it:

```bash
# Kill any existing Clash processes
pkill -f clash-verge

# Wait a moment
sleep 2

# Start Clash Verge (or open from your application menu)
clash-verge &
```

### Step 7: Enable TUN Mode in Clash Verge GUI

1. Open Clash Verge
2. Go to **Settings** (gear icon)
3. Find **TUN Mode** option
4. Toggle it **ON**
5. You may need to enter your password (for the service to create the TUN interface)

---

## Troubleshooting

### Issue: "TUN Mode failed to enable"

**Check 1: Is the service running?**
```bash
systemctl status clash-verge-service
```

If not running:
```bash
sudo systemctl restart clash-verge-service
```

**Check 2: View service logs**
```bash
journalctl -u clash-verge-service -f
```

**What this does:**
- `journalctl` - Query systemd journal (logs)
- `-u clash-verge-service` - Filter by this service
- `-f` - Follow (real-time updates)

### Issue: Network doesn't work after enabling TUN

**Check routing table:**
```bash
ip route show
```

Look for routes through the TUN interface.

**Check if TUN interface exists:**
```bash
ip link show | grep -E "tun|Meta"
```

### Issue: SELinux blocking operations

**Check for recent denials:**
```bash
sudo ausearch -m avc -ts recent | grep clash
```

**Generate and apply a policy:**
```bash
# Generate policy from recent denials
sudo ausearch -m avc -ts recent | audit2allow -M clash-verge-policy

# Apply the policy
sudo semodule -i clash-verge-policy.pp
```

### Issue: DNS not working with TUN

Clash Verge should handle DNS, but if not:

```bash
# Check current DNS
cat /etc/resolv.conf

# Clash typically uses these DNS settings in its config
# Make sure your Clash config has proper dns settings
```

---

## Technical Deep Dive

### How Clash Verge Service Works

```
┌─────────────────────────────────────────────────────────────────┐
│                    System Architecture                          │
│                                                                 │
│  User Space                                                     │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                                                           │  │
│  │   ┌─────────────────┐      ┌─────────────────────────┐   │  │
│  │   │  Clash Verge    │      │  Clash Verge Service    │   │  │
│  │   │  (GUI - User)   │◄────►│  (Root Daemon)          │   │  │
│  │   │                 │ IPC  │                         │   │  │
│  │   │  - UI           │      │  - TUN management       │   │  │
│  │   │  - Config       │      │  - Routing rules        │   │  │
│  │   │  - Profiles     │      │  - iptables/nftables    │   │  │
│  │   └─────────────────┘      └───────────┬─────────────┘   │  │
│  │                                         │                 │  │
│  └─────────────────────────────────────────┼─────────────────┘  │
│                                             │                    │
│  Kernel Space                               │                    │
│  ┌──────────────────────────────────────────┼────────────────┐  │
│  │                                          ▼                │  │
│  │   ┌─────────────────┐      ┌─────────────────────────┐   │  │
│  │   │  TUN Driver     │      │  Netfilter/iptables     │   │  │
│  │   │  (/dev/net/tun) │      │  (Packet filtering)     │   │  │
│  │   └────────┬────────┘      └─────────────────────────┘   │  │
│  │            │                                              │  │
│  │            ▼                                              │  │
│  │   ┌─────────────────────────────────────────────────┐    │  │
│  │   │              Network Stack                       │    │  │
│  │   │  (Routing, IP forwarding, NAT)                   │    │  │
│  │   └─────────────────────────────────────────────────┘    │  │
│  │                                                           │  │
│  └───────────────────────────────────────────────────────────┘  │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

### The Flow of a Network Packet (With TUN)

1. **Application sends packet** (e.g., Flutter app in Genymotion)
2. **Kernel routes packet** based on routing table
3. **TUN interface captures packet** (because of routing rules)
4. **Clash reads from TUN** device file
5. **Clash processes packet** (applies rules, selects proxy)
6. **Clash sends to proxy server**
7. **Response comes back** through proxy
8. **Clash writes to TUN** device
9. **Kernel delivers to application**

### Why Root/Service is Required

| Operation | Required Privilege | Why |
|-----------|-------------------|-----|
| Create TUN interface | `CAP_NET_ADMIN` | Modifies network configuration |
| Modify routing table | `CAP_NET_ADMIN` | Changes how packets are routed |
| Bind port 53 (DNS) | `CAP_NET_BIND_SERVICE` | Ports < 1024 are privileged |
| Raw socket operations | `CAP_NET_RAW` | Direct network access |

### The Service Communication (IPC)

Clash Verge GUI and Service communicate via Unix socket or similar IPC:

```
GUI (User) ──────► Unix Socket ──────► Service (Root)
           "Enable TUN"         Creates TUN, sets routes
           
           ◄────── Response ◄──────
           "TUN enabled"        Confirms success
```

This separation ensures:
- GUI doesn't need root privileges
- Service only performs necessary privileged operations
- Better security isolation

---

## Quick Reference Commands

```bash
# Check TUN module
lsmod | grep tun

# Load TUN module
sudo modprobe tun

# Check/enable IP forwarding
cat /proc/sys/net/ipv4/ip_forward
sudo sysctl -w net.ipv4.ip_forward=1

# Install Clash Verge service
sudo /usr/bin/clash-verge-service-install

# Manage service
sudo systemctl enable --now clash-verge-service
sudo systemctl status clash-verge-service
sudo systemctl restart clash-verge-service

# View logs
journalctl -u clash-verge-service -f

# SELinux
getenforce
sudo setenforce 0  # Temporary permissive

# Firewall
sudo firewall-cmd --zone=trusted --add-interface=tun0 --permanent
sudo firewall-cmd --add-masquerade --permanent
sudo firewall-cmd --reload

# Check network interfaces
ip link show
ip route show

# Uninstall service (if needed)
sudo /usr/bin/clash-verge-service-uninstall
```

---

## Summary

To enable TUN mode in Clash Verge on Fedora:

1. ✅ Ensure TUN kernel module is loaded
2. ✅ Enable IP forwarding
3. ✅ **Install and start clash-verge-service** (most critical)
4. ✅ Configure SELinux (if blocking)
5. ✅ Configure firewall for TUN traffic
6. ✅ Enable TUN mode in Clash Verge GUI

The key insight is that TUN mode requires privileged operations that a normal user application cannot perform. The `clash-verge-service` runs as root and handles these operations on behalf of the GUI application.
