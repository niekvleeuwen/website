# ── Stage 1: build ────────────────────────────────────────────────────────────
FROM ghcr.io/gohugoio/hugo:v0.172.4 AS builder

# The image defaults to an unprivileged user, which cannot write to /src
USER root

WORKDIR /src

# Cache Go module dependencies (Hugo modules)
COPY go.mod go.sum ./
RUN hugo mod get

# Copy the rest of the site source
COPY . .

# Build the static site
RUN hugo --minify

# ── Stage 2: serve ────────────────────────────────────────────────────────────
FROM nginxinc/nginx-unprivileged:1.31.7-alpine3.24

# Copy built site from the builder stage
COPY --from=builder --chown=nginx:nginx /src/public /usr/share/nginx/html

# Drop in a custom Nginx config tuned for static sites
COPY --from=builder /src/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]