# ── Stage 1: build ────────────────────────────────────────────────────────────
FROM hugomods/hugo:exts AS builder

WORKDIR /src

# Cache Go module dependencies (Hugo modules)
COPY go.mod go.sum ./
RUN hugo mod download

# Copy the rest of the site source
COPY . .

# Build the static site
RUN hugo --minify

# ── Stage 2: serve ────────────────────────────────────────────────────────────
FROM nginxinc/nginx-unprivileged:1.29-alpine

# Copy built site from the builder stage
COPY --from=builder --chown=nginx:nginx /src/public /usr/share/nginx/html

# Drop in a custom Nginx config tuned for static sites
COPY --from=builder /src/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]