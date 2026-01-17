# Home Assistant with Caddy Deployment

This project deploys Home Assistant with Caddy as a reverse proxy with automatic TLS certificate management using Let's Encrypt and Cloudflare DNS challenge.

## Prerequisites

- Docker Engine (19.03.9+)
- Docker Compose
- Domain managed by Cloudflare (ha.c3n.one)
- Cloudflare API Token with DNS edit permissions

## Setup Instructions

### 1. Cloudflare API Token

Create a Cloudflare API Token with the following permissions:

1. Go to [Cloudflare Dashboard](https://dash.cloudflare.com/profile/api-tokens)
2. Click "Create Token"
3. Use the "Edit zone DNS" template or create a custom token with:
   - **Permissions**: `Zone → DNS → Edit`
   - **Zone Resources**: `Include → Specific zone → c3n.one`
4. Copy the generated token

### 2. Environment Configuration

Copy the example environment file and fill in your values:

```bash
cp .env.example .env
```

Edit `.env` with your actual values:
- `CF_API_TOKEN`: The API token created in step 1
- `ACME_EMAIL`: Email for Let's Encrypt notifications
- `TZ`: Your timezone (e.g., `America/Los_Angeles`, `Europe/London`, `Asia/Bangkok`)

### 3. Build and Deploy

Ensure your domain `ha.c3n.one` has an A record pointing to your server's IP address in Cloudflare DNS settings.

### 3. Build and Deploy

Build the custom Caddy image and start the services:

```bash
docker compose build
docker compose up -d
```

The first build will take a few minutes as it compiles Caddy with the Cloudflare DNS plugin.

Check the logs:

```bash
docker compose logs -f
```

### 4. DNS Configuration

Once deployed, access Home Assistant at:
- **Home Assistant**: https://ha.c3n.one
- **Traefik Dashboard** (optional): https://traefik.ha.c3n.one

On first access, Home Assistant will guide you through the initial setup wizard.

## Project Structure

```
.
├── docker-compose.yml          # Main orchestration file
├── .env                        # Environment variables (not in git)
├── .env.example               # Template for environment variables
├── caddy/
│   ├── Dockerfile            # Custom Caddy build with Cloudflare plugin
│   ├── Caddyfile             # Caddy configuration
│   ├── data/                 # Certificates (auto-managed, not in git)
│   ├── config/               # Caddy config (auto-managed, not in git)
│   └── logs/                 # Access logs with rotation (not in git)
└── homeassistant/
    └── config/               # Home Assistant configuration (auto-generated)
```

## Services

### Caddy
- Reverse proxy with automatic HTTPS
- Custom build with Cloudflare DNS plugin
- Ports: 80 (HTTP), 443 (HTTPS) - via host networking
- Automatic certificate renewal via Let's Encrypt
- DNS challenge via Cloudflare
- File-based access logs with automatic rotation (100MB/30 days retention)

### Home Assistant
- Home automation platform
- Uses host networking for device discovery
- Privileged mode for device access (USB, Bluetooth)
- Configuration auto-generated on first run

## Troubleshooting

### Certificate Issues

If certificates are not being issued:
1. Check Cloudflare API token permissions
2. Verify DNS records are correct
3. Check Caddy logs: `docker compose logs caddy`
4. Verify environment variables are set correctly in `.env`

### Home Assistant Not Accessible

1. Check if Home Assistant is running: `docker compose ps`
2. Verify host networking: `netstat -tlnp | grep 8123`
3. Check Home Assistant logs: `docker compose logs homeassistant`

### Viewing Caddy Logs

Access logs are stored in `caddy/logs/access.log` with automatic rotation:

```bash
# View recent logs
tail -f caddy/logs/access.log

# View all log files
ls -lh caddy/logs/
```

Caddy automatically rotates logs when they reach 100MB, keeping the last 30 files (30 days).

### Device Access

For USB devices (Zigbee, Z-Wave, etc.):
1. Identify device: `ls -la /dev/tty*`
2. Add device mapping to docker-compose.yml under homeassistant volumes:
   ```yaml
   devices:
     - /dev/ttyUSB0:/dev/ttyUSB0
   ```

## Management Commands

```bash
# Build custom Caddy image
docker compose build

# Start services
docker compose up -d

# Stop services
docker compose down

# View logs
docker compose logs -f [service_name]

# Restart a service
docker compose restart [service_name]

# Rebuild and update
docker compose build --no-cache
docker compose up -d

# Remove everything (including volumes)
docker compose down -v
```

## Security Notes

- Never commit `.env` file to version control
- Keep Cloudflare API token secure
- Home Assistant configuration may contain sensitive data
- Regular backups of `homeassistant/config/` recommended
- Both Caddy and Home Assistant use host networking for simplicity

## Updates

To update Home Assistant:

```bash
docker compose pull homeassistant
docker compose up -d homeassistant
```

To rebuild Caddy with updated plugins:

```bash
docker compose build --no-cache caddy
docker compose up -d caddy
```

## Remote Deployment

To deploy on the remote VM (ha.c3n.one):

```bash
# Copy files to server
scp -r . root@ha.c3n.one:/opt/homeassistant/

# SSH to server
ssh root@ha.c3n.one

# Navigate to directory
cd /opt/homeassistant

# Follow setup steps 2-5 above
```

## References

- [Home Assistant Documentation](https://www.home-assistant.io/)
- [Caddy Documentation](https://caddyserver.com/docs/)
- [Caddy Cloudflare DNS Plugin](https://github.com/caddy-dns/cloudflare)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
