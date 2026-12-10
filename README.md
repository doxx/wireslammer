<p align="center">
  <a href="https://www.doxx.net">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset=".github/logo-dark.svg" width="360">
      <source media="(prefers-color-scheme: light)" srcset=".github/logo-light.svg" width="360">
      <img src=".github/logo-light.svg" alt="doxx.net" width="360">
    </picture>
  </a>
</p>

# WireSlammer
by Barrett Lyon and the doxx.net team

**WireGuard VPN over Any Transport** - Freedom through protocol innovation.

In an era where governments and corporations increasingly control, monitor, and censor Internet traffic, the ability to communicate freely depends on protocols that cannot be easily blocked or identified. WireSlammer demonstrates that with thoughtful protocol design, even the most restrictive networks can be bypassed. Getting WireGuard to work outside of a restrictive network environment enables freedom of communication.

This is the doxx.net mission: **build systems that give power back to individuals**. By releasing both the client and the server as free binaries we ensure that people worldwide can establish their own infrastructure for private VPN communication, independent of any government.

### doxx.net Integration

WireSlammer is fully integrated into the [doxx.net](https://www.doxx.net) secure networking platform. All doxx.net clients (macOS, iOS, Android) use WireSlammer to transport WireGuard VPN traffic through restrictive networks automatically. When a doxx.net client detects that standard WireGuard UDP is blocked, it seamlessly falls back to WireSlammer transports (WebSocket, HTTPS, QUIC) to maintain connectivity.

If you are a doxx.net user, WireSlammer is already working for you. This binary release is for anyone who wants to run their own WireSlammer infrastructure independently.

Please support this project by joining doxx.net https://a0x13.doxx.net and our community on Discord: https://discord.gg/Gr9rByrEzZ

## Source Code and Contributing

This is a semi-closed source project. The binaries are free to download and use under the [LICENSE](LICENSE); the source code is not published here.

We add contributors who are real people looking to advance the project. If we open-sourced the code right now we would expose it to AI, and that would have an impact on the project and on the people who depend on it. Contact us to join as a contributor: https://www.doxx.net or the Discord above.

## Downloads

Prebuilt binaries for every release are on the [Releases](https://github.com/doxx/wireslammer/releases) page. Each release ships `checksums.txt` (SHA-256) alongside the binaries.

| Platform | File |
|----------|------|
| Linux x86_64 | `wireslammer_linux_amd64` |
| Linux ARM64 | `wireslammer_linux_arm64` |
| Linux ARM (32-bit) | `wireslammer_linux_arm` |
| macOS Apple Silicon | `wireslammer_darwin_arm64` |
| macOS Intel | `wireslammer_darwin_amd64` |
| Windows x86_64 | `wireslammer_windows_amd64.exe` |
| FreeBSD x86_64 / ARM64 | `wireslammer_freebsd_amd64`, `wireslammer_freebsd_arm64` |
| OpenBSD x86_64 / ARM64 | `wireslammer_openbsd_amd64`, `wireslammer_openbsd_arm64` |

```bash
# Example: Linux x86_64
curl -LO https://github.com/doxx/wireslammer/releases/latest/download/wireslammer_linux_amd64
curl -LO https://github.com/doxx/wireslammer/releases/latest/download/checksums.txt
sha256sum -c checksums.txt --ignore-missing
chmod +x wireslammer_linux_amd64
./wireslammer_linux_amd64 -version
```

## Table of Contents

- [Source Code and Contributing](#source-code-and-contributing)
- [Downloads](#downloads)

- [Transport Modes](#transport-modes)
- [Quick Start](#quick-start)
- [Architecture](#architecture)
- [WireGuard Configuration](#wireguard-configuration)
- [SSL Certificate Setup](#ssl-certificate-setup)
- [CloudFlare Setup](#cloudflare-setup)
- [Static Routes](#static-routes)
- [Proxy Support](#proxy-support)
- [Command-Line Options](#command-line-options)
- [Transport Protocol Details](#transport-protocol-details)
- [Deployment Checklist](#deployment-checklist)
- [Troubleshooting](#troubleshooting)
- [Windows Setup Guide](#windows-setup-guide)
- [Security Considerations](#security-considerations)

## Transport Modes

- **WebSocket (wss/ws)** - Recommended. CloudFlare compatible, high performance
- **HTTPS (https)** - Works everywhere HTTPS works, with batching and fast-path optimizations
- **QUIC (quic)** - Modern UDP-based transport, excellent performance
- **ICMP (icmp)** - ICMP echo request/reply tunneling. Works on some networks, but unreliable on others. Use with caution.
- **SIP/RTP (sip)** - Tunneling over SIP/RTP protocol. Benefits from QoS priority on many networks. Experimental.


## Quick Start

### WebSocket Mode (Recommended)

**Server:**
```bash
./wireslammer -mode server \
  -listen 0.0.0.0:443 \
  -forward 127.0.0.1:51820 \
  -transport wss \
  -cert /path/to/cert.pem \
  -key /path/to/key.pem
```

**Client:**
```bash
./wireslammer -mode client \
  -listen 127.0.0.1:51820 \
  -transport wss \
  -dest wss://wireslammer.example.com
```

### HTTPS Mode

**Server:**
```bash
./wireslammer -mode server \
  -listen 0.0.0.0:443 \
  -forward 127.0.0.1:51820 \
  -transport https \
  -cert /path/to/cert.pem \
  -key /path/to/key.pem
```

**Client:**
```bash
./wireslammer -mode client \
  -listen 127.0.0.1:51820 \
  -transport https \
  -dest https://wireslammer.example.com
```

### QUIC Mode

**Server:**
```bash
./wireslammer -mode server \
  -listen 0.0.0.0:443 \
  -forward 127.0.0.1:51820 \
  -transport quic \
  -cert /path/to/cert.pem \
  -key /path/to/key.pem
```

**Client:**
```bash
./wireslammer -mode client \
  -listen 127.0.0.1:51820 \
  -transport quic \
  -dest server.example.com:443
```

### ICMP Mode

Requires root/admin privileges.

**Server:**
```bash
sudo ./wireslammer -mode server \
  -transport icmp \
  -forward 127.0.0.1:51820
```

**Client:**
```bash
sudo ./wireslammer -mode client \
  -transport icmp \
  -dest server.example.com
```

**Dual-stack hosts:** On dual-stack hosts, ICMP defaults to IPv4. Client and server must use the same IP version. Use `-4` or `-6` flags to force a specific version.

```bash
sudo ./wireslammer -mode client -transport icmp -dest server.com -4
sudo ./wireslammer -mode client -transport icmp -dest server.com -6
```

**Man-in-the-middle detection:** If you see "Received echoed handshake" warnings and WireGuard handshake fails, an intermediate device (router/firewall) is intercepting ICMP packets. ICMP transport will not work on this network: use WebSocket or HTTPS instead.

### SIP/RTP Mode

**Best for:** Networks with VoIP QoS, bypassing VPN detection, corporate environments

**Server:**
```bash
./wireslammer -mode server \
  -listen 0.0.0.0:5060 \
  -transport sip \
  -forward 127.0.0.1:51820
```

**Client:**
```bash
./wireslammer -mode client \
  -transport sip \
  -dest server.example.com:5060
```

**Dual-stack note:** SIP defaults to IPv4. Use `-4` or `-6` flags to force IP version on dual-stack hosts.

## Architecture

```
+------------------------+             Encrypted VPN Tunnel
|    WireGuard Client    |  ================================
+------------------------+             WireGuard sees direct
            |                          peer at both ends
            | UDP :51820                        ||
            v                                   ||
+------------------------+                      ||
|   WireSlammer Client   |                      ||
+------------------------+                      ||
            |                                   ||
            | WSS / HTTPS / QUIC / ICMP / SIP   ||
            v                                   ||
+------------------------+                      ||
|   Network / Firewall   |                      ||
|     CloudFlare CDN     |                      ||
+------------------------+                      ||
            |                                   ||
            | WSS / HTTPS / QUIC / ICMP / SIP   ||
            v                                   ||
+------------------------+                      ||
|   WireSlammer Server   |                      ||
+------------------------+                      ||
            |                                   ||
            | UDP :51820                        ||
            v                                   ||
+------------------------+             =========||=========
|    WireGuard Server    |  ================================
+------------------------+
```

### Server Side
1. Listens for transport connections (WebSocket/HTTPS/QUIC/etc)
2. For each client, creates a dedicated UDP socket
3. Forwards packets bidirectionally: Transport <-> UDP
4. WireGuard server sees each client from a unique port

### Client Side
1. Listens for UDP packets on localhost:51820
2. Connects to server via selected transport
3. Forwards packets bidirectionally: UDP <-> Transport
4. WireGuard client thinks it is talking directly to the server

### Key Insight
WireGuard identifies peers by public key cryptography, not IP:port. Proxying VPN traffic through any transport works transparently: WireGuard's encryption and authentication remain intact.

## WireGuard Configuration

### Step 1: Start WireSlammer Client

```bash
./wireslammer -mode client \
  -listen 127.0.0.1:51820 \
  -transport wss \
  -dest wss://wireslammer.example.com
```

The client listens on `127.0.0.1:51820` and forwards to your WireSlammer server.

### Step 2: Configure WireGuard Client

Point your WireGuard client to connect to WireSlammer instead of the server directly.

**Original WireGuard config (direct connection):**
```ini
[Interface]
PrivateKey = YOUR_PRIVATE_KEY
Address = 10.0.0.2/32

[Peer]
PublicKey = SERVER_PUBLIC_KEY
Endpoint = wireguard-server.example.com:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
```

**Modified config (via WireSlammer):**
```ini
[Interface]
PrivateKey = YOUR_PRIVATE_KEY
Address = 10.0.0.2/32

[Peer]
PublicKey = SERVER_PUBLIC_KEY
Endpoint = 127.0.0.1:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
```

### Step 3: Bring Up WireGuard

```bash
# Linux
sudo wg-quick up wg0

# macOS: import the configuration file in the WireGuard GUI

# Verify connection
sudo wg show
```

You should see a handshake and data transfer in the WireGuard status.

## SSL Certificate Setup

WireSlammer requires TLS certificates for wss, https, and quic transport modes.

### Option 1: Self-Signed Certificate (Testing)

Generate a self-signed certificate:

```bash
openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes \
  -subj "/C=US/ST=State/L=City/O=Organization/CN=wireslammer.example.com"
```

**Important:** Self-signed certificates require the `-insecure` flag on the client:

```bash
./wireslammer -mode client \
  -listen 127.0.0.1:51820 \
  -transport wss \
  -dest wss://wireslammer.example.com \
  -insecure
```

### Option 2: Let's Encrypt (Production)

Using certbot:

```bash
sudo apt-get install certbot  # Debian/Ubuntu
# or
brew install certbot          # macOS

sudo certbot certonly --standalone -d wireslammer.example.com

# Certificates will be at:
# /etc/letsencrypt/live/wireslammer.example.com/fullchain.pem
# /etc/letsencrypt/live/wireslammer.example.com/privkey.pem
```

Start server:

```bash
./wireslammer -mode server \
  -listen 0.0.0.0:443 \
  -forward 127.0.0.1:51820 \
  -transport wss \
  -cert /etc/letsencrypt/live/wireslammer.example.com/fullchain.pem \
  -key /etc/letsencrypt/live/wireslammer.example.com/privkey.pem
```

### Option 3: CloudFlare Origin Certificate

See [CloudFlare Setup](#cloudflare-setup) below.

## CloudFlare Setup

**Supported transports:** WebSocket (wss) and HTTPS only. QUIC does not work through CloudFlare CDN.

### Origin Certificate

1. Go to: CloudFlare Dashboard - SSL/TLS - Origin Server
2. Click "Create Certificate"
3. Save as `origin-cert.pem` and `origin-key.pem`

### SSL Mode

Set SSL/TLS mode to **"Full (strict)"**

### Run Server

```bash
./wireslammer -mode server \
  -listen 0.0.0.0:443 \
  -forward 127.0.0.1:51820 \
  -transport https \
  -cert origin-cert.pem \
  -key origin-key.pem
```

### CloudFlare Routing (Same-Host Deployments)

When running WireGuard and WireSlammer client on the same machine with `AllowedIPs = 0.0.0.0/0`, WireGuard will route your WireSlammer traffic through the tunnel, creating a routing loop.

**Symptoms:** Works for ~30 seconds then timeouts (`context deadline exceeded`). Client reconnects with new session IDs. Server shows stale sessions after 2 minutes.

**Recommended solution:** Run WireSlammer client on a separate machine, VM, container, or router. Then point WireGuard to that device's IP: `Endpoint = 192.168.1.100:51820`

**Alternative:** Add static routes for all CloudFlare IP ranges before starting WireGuard. See [Static Routes](#static-routes) for details.

**Complexity warning:** CloudFlare has 15+ IP ranges that change periodically. Static routes require ongoing maintenance. The separate machine approach is strongly preferred.

## Static Routes

### When You Need Them

Static routes are required when running WireGuard client and WireSlammer client on the **same machine** with `AllowedIPs = 0.0.0.0/0`. Without a static route, WireGuard routes WireSlammer's outbound packets through the tunnel, creating a loop.

This is especially critical for QUIC transport (UDP-based). WebSocket and HTTPS transports are more resilient but static routes are still recommended.

### When You Do NOT Need Them

- Phone to computer, laptop to server, or any setup where WireGuard and WireSlammer are on different devices
- WireGuard is not using `AllowedIPs = 0.0.0.0/0`

### Adding a Static Route

Add a route for the WireSlammer server IP to use your default gateway **before starting WireGuard**.

**Linux:**
```bash
# Find your default gateway
ip route show default
# Example: default via 192.168.1.1 dev eth0

sudo ip route add SERVER_IP/32 via 192.168.1.1 dev eth0
```

**macOS:**
```bash
# Find your default gateway
netstat -nr | grep default

sudo route add -host SERVER_IP 192.168.1.1
```

**Windows (PowerShell as Administrator):**
```powershell
route ADD SERVER_IP MASK 255.255.255.255 192.168.1.1
```

### CloudFlare IP Ranges

When using CloudFlare, you need static routes for all CloudFlare IP ranges (check https://www.cloudflare.com/ips/ for current list):

```bash
173.245.48.0/20    103.21.244.0/22    103.22.200.0/22    103.31.4.0/22
141.101.64.0/18    108.162.192.0/18   190.93.240.0/20    188.114.96.0/20
197.234.240.0/22   198.41.128.0/17    162.158.0.0/15     104.16.0.0/13
104.24.0.0/14      172.64.0.0/13      131.0.72.0/22
```

**Linux script:**
```bash
#!/bin/bash
GW=$(ip route show default | awk '/default/ {print $3}')
IFACE=$(ip route show default | awk '/default/ {print $5}')

for range in 173.245.48.0/20 103.21.244.0/22 103.22.200.0/22 103.31.4.0/22 \
             141.101.64.0/18 108.162.192.0/18 190.93.240.0/20 188.114.96.0/20 \
             197.234.240.0/22 198.41.128.0/17 162.158.0.0/15 104.16.0.0/13 \
             104.24.0.0/14 172.64.0.0/13 131.0.72.0/22; do
    sudo ip route add $range via $GW dev $IFACE 2>/dev/null || true
done
```

### Permanent Static Routes (Linux)

```bash
echo "ip route add SERVER_IP/32 via 192.168.1.1" | sudo tee /etc/network/if-up.d/wireslammer-route
sudo chmod +x /etc/network/if-up.d/wireslammer-route
```

### QUIC Transport Note

QUIC uses UDP and will definitely route through the VPN tunnel without a static route. QUIC transport uses stream-only mode (no datagrams) to preserve packet ordering for WireGuard, which adds ~10-50ms latency but ensures TCP works correctly inside the VPN.

## Proxy Support

HTTPS transport supports SOCKS5, HTTP, and HTTPS proxies.

```bash
# SOCKS5
./wireslammer -mode client -transport https -dest https://server.com \
  -proxy socks5://127.0.0.1:9050

# SOCKS5 with authentication
./wireslammer -mode client -transport https -dest https://server.com \
  -proxy socks5://username:password@proxy.example.com:1080

# HTTP/HTTPS proxy
./wireslammer -mode client -transport https -dest https://server.com \
  -proxy http://proxy.example.com:8080

# HTTP/HTTPS proxy with authentication
./wireslammer -mode client -transport https -dest https://server.com \
  -proxy http://username:password@proxy.example.com:8080
```

**Format:** `scheme://[user:pass@]host:port`
- Supported schemes: `socks5`, `http`, `https`
- Authentication is optional (user:pass@)
- Special characters in password may need URL encoding

## Command-Line Options

### Server Mode

| Flag | Description | Default |
|------|-------------|---------|
| `-mode server` | Run as server | *required* |
| `-listen <addr:port>` | Listen address | `0.0.0.0:443` |
| `-forward <addr:port>` | UDP forward destination | `127.0.0.1:51820` |
| `-transport <mode>` | Transport protocol | `wss` |
| `-cert <path>` | TLS certificate | *required for wss/https/quic* |
| `-key <path>` | TLS private key | *required for wss/https/quic* |
| `-debug` | Enable debug logging | `false` |

### Client Mode

| Flag | Description | Default |
|------|-------------|---------|
| `-mode client` | Run as client | *required* |
| `-listen <addr:port>` | UDP listen address | `127.0.0.1:51820` |
| `-dest <url>` | Server URL | *required* |
| `-transport <mode>` | Transport protocol | `wss` |
| `-proxy <url>` | Proxy URL (HTTPS only) | none |
| `-sni <hostname>` | Override SNI server name | none |
| `-no-sni` | Disable SNI | `false` |
| `-insecure` | Skip TLS verification | `false` |
| `-reconnect` | Auto-reconnect | `true` |
| `-debug` | Enable debug logging | `false` |

## Transport Protocol Details

### WebSocket (wss/ws)

**Best for:** CloudFlare, CDNs, general use, high performance

- Native WebSocket protocol with binary frames
- Works through HTTP proxies
- CloudFlare compatible
- Ping/pong keep-alive (50s interval)
- Requires TLS certificate (server listen: `0.0.0.0:443`)

### HTTPS (https)

**Best for:** Maximum compatibility, CloudFlare compatible

- HTTP POST/GET request-based transport
- Write batching (32KB or 10ms timeout)
- ICMP fast-path for low latency
- SOCKS5/HTTP/HTTPS proxy support
- CloudFlare-optimized headers and timeouts
- 4 browser emulation profiles (Chrome, Firefox, Edge, Safari) with random selection per session
- Browser-specific TLS fingerprints (cipher suites, curves)
- Enhanced path obfuscation (28 realistic web paths)
- Apache/PHP server headers for stealth
- Single TCP connection to prevent packet reordering through CDN
- Apache-style HTTP logging in debug mode
- Requires TLS certificate (server listen: `0.0.0.0:443`)

**CloudFlare compatibility:** Proper Sec-Ch-UA and Sec-Fetch-* headers, system certificate pool validation, 30-second timeouts for CDN routing delays, serial HTTP connections prevent reordering.

### QUIC (quic)

**Best for:** Direct connections, modern networks, UDP-friendly environments

**CloudFlare: NOT SUPPORTED.** CloudFlare only proxies TCP traffic to origin servers, not UDP/QUIC. Use WebSocket or HTTPS for CloudFlare deployments.

- UDP-based (not blocked by TCP firewalls)
- Built-in TLS 1.3 with browser-specific fingerprinting
- Stream multiplexing
- Fast handshake
- Packet fragmentation and reordering
- Requires TLS certificate (server listen: `0.0.0.0:443`)

### ICMP (icmp)

**Best for:** Captive portals, WiFi networks that allow ICMP without authentication, bypassing port-based filtering

- Client sends Echo Requests (Type 8), server sends Echo Replies (Type 0): looks like normal ping traffic
- IPv4 and IPv6 support with `-4`/`-6` flags
- Session authentication with magic handshake (blocks random ICMP)
- Automatic fragmentation for packets >1400 bytes
- Adaptive timeout based on measured RTT
- Man-in-the-middle detection
- No listen port (uses raw ICMP), no TLS certificate required
- Requires root/admin privileges (raw sockets)

**When it works well:** Captive portal bypass (hotel/airport WiFi), networks that block all ports but allow ICMP, low-latency stable connections (<100ms RTT, <1% packet loss).

**When it struggles:** High packet loss environments (flights, satellites), networks with aggressive ICMP rate limiting, high-latency links (>500ms) with jitter.

#### ICMP and NAT

Most NAT devices rate-limit ICMP (50-200 packets/second) because it is commonly used in DDoS attacks. Symptoms include sequence gaps in debug logs, latency spikes, connection timeouts under load, and connections that work when idle but fail under use.

**Good for behind NAT:** Chat apps, SSH sessions, basic web browsing, email.

**Not recommended behind NAT:** Video streaming, large file downloads, gaming, anything requiring sustained bandwidth.

On direct connections without consumer NAT (datacenter to datacenter), ICMP transport achieves near-line-rate throughput with consistent low latency.

**Performance tips:**
- Lower WireGuard MTU to 1280 to reduce fragmentation
- Use `-stats` flag to monitor latency and packet flow
- If downloads are slow, check server logs for "WARNING: No request seq in queue" (indicates rate limiting)

#### Related ICMP Tunnel Projects

- [icmptunnel](https://github.com/DhavalKapil/icmptunnel) - Simple ICMP tunnel for Linux
- [ptunnel](http://www.cs.uit.no/~daniels/PingTunnel/) - Ping tunnel with proxy support
- [hans](http://code.gerade.org/hans/) - IP over ICMP
- [pingtunnel](https://github.com/esrrhs/pingtunnel) - Go-based ICMP/UDP tunnel

### SIP/RTP (sip)

**Best for:** Networks with VoIP QoS, corporate environments

- Tunneling over SIP signaling and RTP media streams
- Benefits from QoS priority on many networks
- Experimental

## Deployment Checklist

### Same-Host Setup (WireGuard + WireSlammer on Same Machine)

Follow these steps in order:

1. **Generate or obtain SSL certificate**
   - Self-signed: `openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes`
   - Or use Let's Encrypt / CloudFlare Origin cert

2. **Start WireSlammer server** (on remote machine)
   ```bash
   ./wireslammer -mode server -listen 0.0.0.0:443 -forward 127.0.0.1:51820 \
     -transport wss -cert cert.pem -key key.pem
   ```

3. **Add static route** (on client machine, before starting WireGuard)
   ```bash
   # Linux
   sudo ip route add SERVER_IP/32 via YOUR_GATEWAY dev YOUR_INTERFACE
   # macOS
   sudo route add -host SERVER_IP YOUR_GATEWAY
   # Windows
   route ADD SERVER_IP MASK 255.255.255.255 YOUR_GATEWAY
   ```

4. **Start WireSlammer client** (on client machine)
   ```bash
   ./wireslammer -mode client -listen 127.0.0.1:51820 -transport wss \
     -dest wss://SERVER_HOSTNAME
   ```

5. **Update WireGuard config**: set `Endpoint = 127.0.0.1:51820`

6. **Start WireGuard**
   ```bash
   sudo wg-quick up wg0
   ```

7. **Verify connection**
   ```bash
   sudo wg show
   ping 10.0.0.1
   ```

### Remote Setup (Phone to Computer, Laptop to Server, etc.)

No static route needed.

1. Generate/obtain SSL certificate (server machine)
2. Start WireSlammer server (remote machine)
3. Start WireSlammer client (local machine)
4. Update WireGuard config: `Endpoint = 127.0.0.1:51820`
5. Start WireGuard
6. Verify connection

### Common Mistakes

- Starting WireGuard before adding static route (same-host only)
- Using self-signed cert without `-insecure` flag
- Firewall blocking server port (443, etc.)
- Wrong `Endpoint` in WireGuard config (should be `127.0.0.1:51820`)
- Certificate hostname does not match `-dest` hostname

## Troubleshooting

### Connection Works Then Breaks (Same-Host Setup)

**Symptom:** WireGuard connects initially, shows handshake, then stops working.

**Cause:** Missing static route. WireGuard's `AllowedIPs = 0.0.0.0/0` routes WireSlammer traffic through the tunnel, creating a loop.

**Solution:** Add a static route before starting WireGuard. See [Static Routes](#static-routes).

### HTTPS Transport Timeouts After 30 Seconds (CloudFlare)

**Symptom:** `context deadline exceeded` errors, client reconnects with new session IDs.

**Cause:** WireGuard routing WireSlammer's CloudFlare traffic through the tunnel (routing loop).

**Quick check:**
```bash
ip route get 104.16.0.1  # Should show your default gateway, not the tunnel interface
```

**Solutions:** Run WireSlammer client on a separate machine (easiest), add CloudFlare IP static routes, or switch to wss transport.

### TLS Certificate Errors

**`x509: certificate signed by unknown authority`:**
```bash
./wireslammer -mode client -dest wss://server.com -insecure
```

**Hostname mismatch (connecting to IP but cert is for hostname):**
```bash
./wireslammer -mode client -dest wss://203.0.113.10 -sni server.com
```

**Expired certificate:**
```bash
openssl x509 -in cert.pem -noout -enddate
```

### Connection Fails to Establish

```bash
# Check DNS
nslookup wireslammer.example.com

# Check TLS
openssl s_client -connect wireslammer.example.com:443

# Test WebSocket
curl -i -N -H "Connection: Upgrade" \
  -H "Upgrade: websocket" \
  -H "Sec-WebSocket-Version: 13" \
  -H "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==" \
  https://wireslammer.example.com/

# Check firewall (server side)
sudo ufw allow 443/tcp

# Test port connectivity (client side)
nc -zv wireslammer.example.com 443
```

### WireGuard Handshake Fails

```bash
# Check WireSlammer is receiving
sudo tcpdump -i lo port 51820

# Check WireGuard status
sudo wg show

# Enable debug logging on both sides
./wireslammer -mode server -debug ...
./wireslammer -mode client -debug ...
```

### High Latency or Packet Loss

- **QUIC:** Ensure static route is configured (same-host). Check that UDP is not throttled by ISP. Try HTTPS as alternative.
- **HTTPS:** Some overhead is normal for request/response. Use WebSocket for better performance.
- **WebSocket:** Should have lowest latency. Check CloudFlare settings if using CDN.

## Windows Setup Guide

Windows requires additional configuration: adjusted WireGuard MTU and AllowedIPs, firewall rules to prevent DNS leaks, and ICMP firewall rules for ICMP transport.

### Requirements

- Windows 10/11 with Administrator access
- WireGuard for Windows installed
- WireSlammer binary (`wireslammer_windows_amd64.exe`)

### Quick Start (Windows)

**Step 1: Enable PowerShell Scripts**

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

**Step 2: Organize Files**

```
C:\wireslammer\
  bin\
    wireslammer_windows_amd64.exe
    vpn-on.ps1
    vpn-off.ps1
  config\
    wireslammer.conf
```

**Step 3: WireGuard Configuration for Windows**

```ini
[Interface]
PrivateKey = YOUR_PRIVATE_KEY
Address = YOUR_VPN_IP
DNS = 10.10.10.10
MTU = 1280

[Peer]
PublicKey = SERVER_PUBLIC_KEY
Endpoint = 127.0.0.1:51820
AllowedIPs = 10.10.10.10/32, 127.0.0.1/32, 0.0.0.0/1, 128.0.0.0/1
PersistentKeepalive = 25
```

Key settings:
- `MTU = 1280`: Windows minimum MTU value, required for reliable operation
- `AllowedIPs`: Uses split routing (`0.0.0.0/1, 128.0.0.0/1`) instead of `0.0.0.0/0` to avoid routing conflicts with the local WireSlammer proxy
- `Endpoint = 127.0.0.1:51820`: Points to local WireSlammer client

### Starting (Windows)

Follow this order every time:

**A. Enable VPN mode:**
```powershell
cd C:\wireslammer\bin
.\vpn-on.ps1
```

This applies Windows registry changes to prevent DNS leaks, removes DNS settings from your WiFi/Ethernet adapter, creates firewall rules, and enables ICMP rules.

**WARNING:** After running `vpn-on.ps1`, your internet will not work until you complete steps B and C (start WireSlammer and activate the VPN).

**B. Start WireSlammer Client:**
```powershell
# WSS Mode (most reliable)
.\wireslammer_windows_amd64.exe -mode client -listen 127.0.0.1:51820 -transport wss -dest wss://SERVER:443

# ICMP Mode (for restrictive networks)
.\wireslammer_windows_amd64.exe -mode client -listen 127.0.0.1:51820 -transport icmp -dest SERVER
```

Leave this PowerShell window open.

**C. Start WireGuard:** Open WireGuard app, activate your wireslammer tunnel, verify "Latest handshake" shows a recent time.

### Stopping (Windows)

Follow this order every time:

1. Open WireGuard app, click **Deactivate**
2. Press `Ctrl+C` in the WireSlammer PowerShell window
3. Restore normal networking:
   ```powershell
   cd C:\wireslammer\bin
   .\vpn-off.ps1
   ```

### Verify No DNS Leaks

With WireSlammer connected, visit https://ipleak.net. Both your IP address and DNS servers should show your VPN provider. No ISP information should appear.

### Windows Troubleshooting

| Problem | Solution |
|---------|----------|
| Internet does not work after vpn-on.ps1 | Normal: start WireSlammer and activate VPN to restore internet |
| WireSlammer does not show "Connected" | Check SERVER:PORT is correct, verify server is running |
| WireGuard shows Active but no handshake | Ensure WireSlammer is running first, check port matches |
| "Cannot run scripts" error | Run as Administrator, or: `powershell -ExecutionPolicy Bypass -File .\vpn-on.ps1` |
| Internet does not work after stopping | Run `vpn-off.ps1` as Administrator, or restart computer |
| DNS still leaking | Run `vpn-on.ps1` before starting WireSlammer, restart after first setup |
| ICMP mode not working | Run as Administrator, ensure `vpn-on.ps1` was run, check ICMP: `ping 8.8.8.8` |

### PowerShell Scripts

The `scripts/` directory contains:
- `vpn-on.ps1`: Enable VPN mode (run before connecting)
- `vpn-off.ps1`: Disable VPN mode (run after disconnecting)

## Security Considerations

- WireGuard's VPN cryptography is preserved: WireSlammer only handles transport
- TLS encrypts the WebSocket/HTTPS/QUIC tunnel itself
- No authentication in WireSlammer: WireGuard handles VPN peer authentication
- No logging of traffic content
- Session IDs are randomly generated per connection

## Known Issues

1. **ICMP Transport:** Works well on non-NAT networks (datacenter, direct ethernet). NAT devices rate-limit ICMP causing packet loss under load. Best for low-bandwidth apps (chat, SSH, basic web). Not suitable for streaming, large downloads, or gaming. See [ICMP and NAT](#icmp-and-nat) for details.

2. **CloudFlare WebSocket timeout:** Some CloudFlare configurations timeout connections under 60 seconds.

## Requirements

- Go 1.19 or later
- WireGuard installed on both client and server
- Valid TLS certificate (for wss/https/quic modes)
- Root/admin privileges (for icmp server mode)

## Dependencies

- `github.com/gorilla/websocket` - WebSocket implementation
- `github.com/quic-go/quic-go` - QUIC protocol
- `golang.org/x/net/icmp` - ICMP support
- `golang.org/x/net/proxy` - SOCKS5 proxy support

## License

MIT License with Commons Clause and a Commercial VPN Restriction. Full text in [LICENSE](LICENSE).

In short:

- **Free for individuals and non-commercial use.** Personal use, self-hosting for yourself and your community, academic and non-commercial research, education, journalism, human rights work, internal corporate use, and open source projects are all permitted.
- **Individuals may use WireSlammer with a commercial VPN.** If you subscribe to a VPN service and want to carry your own traffic to it over WireSlammer, that is personal use and is allowed.
- **Commercial VPN, proxy and tunneling products may not incorporate WireSlammer or its techniques.** Bundling the code, running it as part of a paid service's infrastructure, or re-implementing its transports in a commercial product requires a separate commercial license from doxx.net.
- **Not for censors.** DPI/firewall vendors, blocking-oriented research, and government censorship or surveillance programs may not use the software. Researchers improving the software or practicing responsible disclosure are welcome.

Copyright (c) 2025-2026 Barrett Lyon / doxx.net corp

## Credits

Built by Barrett Lyon and the [doxx.net](https://www.doxx.net) team. WireSlammer powers the VPN transport layer across all doxx.net clients. Released for free as part of our mission to give power back to individuals.

Tell your agent to read https://config.doxx.net to get started securing, building, and using doxx.net.

- Website: https://www.doxx.net
- Portal: https://app.doxx.net
- Discord: https://discord.gg/Gr9rByrEzZ
- X: [@doxxnet](https://x.com/doxxnet) and [@BarrettLyon](https://x.com/BarrettLyon)
- LinkedIn: [doxx.net](https://www.linkedin.com/company/109667793) and [Barrett Lyon](https://www.linkedin.com/in/blyon/)

---

*WireSlammer - Freedom through protocol innovation*
