# Multi-stage production Dockerfile for RemoteCare Backend
# Stage 1: Build Stage
FROM node:20-alpine AS builder

WORKDIR /app

COPY package*.json tsconfig.json ./
RUN npm ci

COPY src ./src
RUN npm run build

# Stage 2: Runtime Stage (Lightweight & Non-root)
FROM node:20-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production
ENV PORT=3000

# Install dumb-init for proper signal forwarding
RUN apk add --no-cache dumb-init curl

COPY package*.json ./
RUN npm ci --only=production

COPY --from=builder /app/dist ./dist

# Security: Run as non-privileged non-root user
USER node

EXPOSE 3000

# Health check probe
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:3000/health/live || exit 1

ENTRYPOINT ["/usr/bin/dumb-init", "--"]
CMD ["node", "dist/server.js"]
