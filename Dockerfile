# ----------------------------------------------------------
# Stage 1: Build Stage
# ----------------------------------------------------------
FROM node:24.11.0-alpine3.22 AS builder

RUN apk update --no-cache
WORKDIR /app

ARG NODE_ENV=production
ENV NODE_ENV=${NODE_ENV}

COPY package.json package-lock.json ./
RUN npm install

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

# timezone
RUN cp /usr/share/zoneinfo/Asia/Bangkok /etc/localtime

# ------------------------------
# Dynamic port
# ------------------------------
ARG APPLICATION_PORT=8001
ENV APPLICATION_PORT=${APPLICATION_PORT}
EXPOSE ${APPLICATION_PORT}

# ----------------------------------------------------------
# 🔧 FIX: Create required Nginx cache directories
# ----------------------------------------------------------
RUN mkdir -p \
      /data/nginx/cache \
      /data/nginx/cache/client_temp \
      /data/nginx/cache/proxy_temp \
      /data/nginx/cache/fastcgi_temp \
      /data/nginx/cache/uwsgi_temp \
      /data/nginx/cache/scgi_temp \
    && chown -R nginx:nginx /data/nginx

# ----------------------------------------------------------
# 🔧 (Optional but recommended)
# Also fix default nginx cache directory
# ----------------------------------------------------------
RUN mkdir -p \
      /var/cache/nginx/client_temp \
      /var/cache/nginx/proxy_temp \
      /var/cache/nginx/fastcgi_temp \
      /var/cache/nginx/uwsgi_temp \
      /var/cache/nginx/scgi_temp \
    && chown -R nginx:nginx /var/cache/nginx

# ----------------------------------------------------------
# Copy configurations and static assets
# ----------------------------------------------------------
COPY --from=builder /app/nginx.conf /etc/nginx/nginx.conf
COPY --from=builder /app/dist /usr/share/nginx/html

# Run as nginx user
USER nginx

CMD ["nginx", "-g", "daemon off;"]
