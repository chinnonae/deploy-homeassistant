# Stage 1: Build Caddy with Cloudflare DNS plugin
FROM caddy:builder AS builder

RUN xcaddy build \
    --with github.com/caddy-dns/cloudflare

# Stage 2: Runtime image
FROM caddy:latest

# Copy the custom-built Caddy binary from builder stage
COPY --from=builder /usr/bin/caddy /usr/bin/caddy
