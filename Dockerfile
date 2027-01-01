# syntax=docker/dockerfile:1

# NoteShip image for the Umami app.
# There are four stages. Only the last one is shipped, so the build tools and
# the source code do not end up in the final image.

# ---------- Stage 1: base ----------
# Small Linux image with Node.js, plus pnpm in the version package.json asks for.
FROM node:22-alpine AS base
RUN npm install -g pnpm@12.3.4
WORKDIR /app

# ---------- Stage 2: build ----------
# Installs all packages and builds the app.
FROM base AS build

# Copy only the package lists first. Docker then reuses the installed packages
# from its cache as long as these files do not change.
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY packages/api-client/package.json packages/api-client/
COPY packages/mcp/package.json packages/mcp/
COPY packages/mcp/bin packages/mcp/bin/
RUN pnpm install --frozen-lockfile

COPY . .
# Umami keeps its request middleware for containers in this separate file.
RUN cp docker/proxy.ts src/proxy.ts

# The build only needs a database address to exist. It does not connect to it.
ENV DATABASE_URL=postgresql://build:build@localhost:5432/build \
    NEXT_TELEMETRY_DISABLED=1
RUN pnpm run build:docker

# ---------- Stage 3: migrate ----------
# A small folder with only the Prisma tool, which creates the database tables.
# The version matches pnpm-lock.yaml.
FROM node:22-alpine AS migrate
WORKDIR /migrate
RUN npm init -y > /dev/null \
    && npm install --no-audit --no-fund prisma@7.10.1 dotenv@18.0.10
COPY prisma ./prisma
COPY prisma.config.ts ./

# ---------- Stage 4: final image ----------
FROM node:22-alpine AS final
WORKDIR /app

ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    HOSTNAME=0.0.0.0 \
    PORT=3000

# "node" is a normal user that already exists in the Node image. Files stay owned
# by root, so the running app cannot change its own code.
COPY --from=migrate /migrate /migrate
COPY --from=build /app/.next/standalone ./
COPY --from=build /app/.next/static ./.next/static
COPY --from=build /app/public ./public
COPY --from=build /app/geo ./geo
COPY docker/entrypoint.sh /entrypoint.sh

USER node
EXPOSE 3000

# Docker asks the app every 10 seconds if it still answers.
HEALTHCHECK --interval=10s --timeout=5s --start-period=60s --retries=5 \
    CMD wget -q -O /dev/null http://127.0.0.1:3000/api/heartbeat || exit 1

CMD ["sh", "/entrypoint.sh"]
