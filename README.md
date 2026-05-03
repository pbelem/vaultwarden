# 🛡️ Self-Hosted Private Password Vault

This project consists of a private password management server, utilizing Vaultwarden for encrypted storage, Caddy as a reverse proxy to guarantee HTTPS, and Tailscale to create a private network tunnel without exposing any ports to the public internet.

## 🏗️ Architecture Flow

1. **Client Request**: You open the browser or app and type your custom URL (`https://YOUR-HOST.HERE.ts.net`).
2. **Mesh VPN (Tailscale)**: Tailscale identifies that this address belongs to your machine and creates an encrypted tunnel to it.
3. **Reverse Proxy (Caddy)**: Caddy receives this call on port 443, validates the certificate (the green padlock), and understands: "This is for Vaultwarden!".
4. **Application (Vaultwarden)**: Caddy forwards the request to the Vaultwarden container via Docker's internal network.
5. **Database**: Vaultwarden queries the SQLite database, returns the data, and the path is traced back to your screen.

## 📋 Prerequisites

* A Linux host (e.g., CachyOS, NixOS, or Debian)
* Docker and Docker Compose installed
* A [Tailscale](https://tailscale.com/download) account

## 🚀 Installation & Setup

### 1. Tailscale & HTTPS MagicDNS

Install Tailscale on your host machine to join your private mesh network:

```bash
curl -fsSL [https://tailscale.com/install.sh](https://tailscale.com/install.sh) | sh
```

Authenticate and log in:
```bash
sudo tailscale up
```

In your Tailscale Admin Console, enable **HTTPS MagicDNS**.

Generate the SSL certificates for your host so Caddy can use them:

```bash
tailscale status --json | grep DNSName
```
copy your host name and use it in next command

```bash
mkdir certs
cd certs
sudo tailscale cert YOUR-HOST.taile1246f2.ts.net
```

Move the generated `.crt` and `.key` files to the `certs/` folder in the project directory. Secure the permissions:
```bash
sudo chown -R user:users ~/Docker/vaultwarden/certs
chmod 644 ~/Docker/vaultwarden/certs/*.crt
chmod 600 ~/Docker/vaultwarden/certs/*.key
```

### 2. Deployment

The Caddy reverse proxy receives the encrypted connection and directs it to the Vaultwarden container. To download the images and spin up the containers in detached mode, run:

```bash
docker compose up -d
```

Your vault is now exclusively accessible via your secure Tailscale URL.

## 💾 Automated Backups

**ATTENTION!! IT IS IMPORTANT TO BACKUP.** Vaultwarden stores your passwords locally in a single file: `db.sqlite3`.

This project utilizes a custom bash script (`backup_vault.sh`) running via `cron`. It safely exports the SQLite database using the `.backup` command to prevent corruption of active data, automatically retaining only the 3 most recent versions to save disk space.

To automate the backup daily at 3 AM:
```bash
crontab -e
# Add the following line:
# 00 03 * * * /bin/bash /path/to/backup_vault.sh >> /path/to/backup.log 2>&1
```

## 📈 Health & Uptime Monitoring

Service uptime is actively monitored via a `cron` heartbeat script (`heartbeat.sh`). It checks the root domain (`/`). If the server responds with HTTP 200 OK, it silently pings an external monitor (e.g., Better Stack). If the server loses power or the container crashes, the monitor detects the missing signal and triggers an email alert.

You can configure your machine in the BIOS to automatically restart in case of a power outage, when the power returns. The location may vary depending on your motherboard manufacturer.

ASUS setup:

advanced>APM configuration>Restore AC Power Loss>Last State

## 📱 Mobile Integration

To use your self-hosted vault on your smartphone:
1. Download the **Bitwarden** and **Tailscale** applications on your phone.
2. Keep Tailscale active to access your private mesh network.
3. Log in using your local URL. 
4. Enable Bitwarden as your default password manager and disable password saving in your mobile browser.
