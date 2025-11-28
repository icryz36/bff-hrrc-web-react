# ----------------------------------------------------------
# Stage 1: Build Stage
# ----------------------------------------------------------
FROM node:24.11.0-alpine3.22 AS builder

RUN apk update --no-cache
WORKDIR /app

# ------------------------------
# Build-time environment variables
# ------------------------------
ARG NODE_ENV=production
ENV NODE_ENV=${NODE_ENV}

# ------------------------------
# Install dependencies
# ------------------------------
COPY package.json package-lock.json ./
RUN npm install

# ------------------------------
# Handle environment file
# ------------------------------
RUN if [ -f ".env.${NODE_ENV}" ]; then \
        cp ".env.${NODE_ENV}" .env; \
    else \
        echo "⚠️ .env.${NODE_ENV} not found → using .env"; \
    fi

COPY . .
RUN npm run build:uat

# ----------------------------------------------------------
# Stage 2: Runtime (Nginx)
# ----------------------------------------------------------
FROM nginx:1.29-alpine3.22

RUN apk update --no-cache && \
    apk add --no-cache tzdata

# Set timezone
RUN cp /usr/share/zoneinfo/Asia/Bangkok /etc/localtime

# ------------------------------
# Accept runtime port from build-arg
# ------------------------------
ARG APPLICATION_PORT=8001
ENV APPLICATION_PORT=${APPLICATION_PORT}

# EXPOSE dynamic port
EXPOSE ${APPLICATION_PORT}

# ----------------------------------------------------------
# FIX: Nginx permission denied on /var/cache/nginx
# ----------------------------------------------------------
RUN mkdir -p \
      /var/cache/nginx \
      /var/cache/nginx/client_temp \
      /var/cache/nginx/proxy_temp \
      /var/cache/nginx/fastcgi_temp \
      /var/cache/nginx/uwsgi_temp \
      /var/cache/nginx/scgi_temp \
    && chown -R nginx:nginx /var/cache/nginx

# ----------------------------------------------------------
# Nginx configuration + build output
# ----------------------------------------------------------
COPY --from=builder /app/nginx.conf /etc/nginx/nginx.conf
COPY --from=builder /app/dist /usr/share/nginx/html

# Switch to non-root (security best practice)
USER nginx

CMD ["nginx", "-g", "daemon off;"]
