# Stage 1: Build React app
FROM node:18-alpine AS builder
WORKDIR /app

# Copy package files from app/ subdirectory
COPY app/package.json app/yarn.lock ./
RUN yarn install --frozen-lockfile

# Copy source and build
COPY app/ .
RUN yarn build

# Stage 2: Production nginx
FROM nginx:1.25-alpine

# Copy built assets
COPY --from=builder /app/build /usr/share/nginx/html

# Copy nginx config
COPY nginx.conf /etc/nginx/nginx.conf

# Create directories for non-root nginx
RUN mkdir -p /tmp/client_temp /tmp/proxy_temp /tmp/fastcgi_temp /tmp/uwsgi_temp /tmp/scgi_temp && \
    mkdir -p /etc/wiremock-ui && \
    chown -R nginx:nginx /tmp /var/cache/nginx /var/log/nginx /etc/wiremock-ui && \
    chmod -R 755 /tmp

# Default config (will be overwritten by ConfigMap mount in Kubernetes)
RUN echo '{"servers":[]}' > /etc/wiremock-ui/defaultServers.json && \
    chown nginx:nginx /etc/wiremock-ui/defaultServers.json

EXPOSE 8080
USER nginx
CMD ["nginx", "-g", "daemon off;"]
