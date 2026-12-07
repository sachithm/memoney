# memoney — Next.js 16 + Prisma (Postgres in production)
FROM node:22-bookworm-slim

WORKDIR /app

# Prisma's engine needs OpenSSL (absent from slim images)
RUN apt-get update && apt-get install -y --no-install-recommends openssl ca-certificates && rm -rf /var/lib/apt/lists/*

# Install deps (dev deps included — needed for `prisma` CLI and the build)
COPY package.json package-lock.json ./
RUN npm install

# Copy the rest of the source
COPY . .

# Generate the Prisma client against the Postgres schema
RUN npx prisma generate --schema prisma/schema.production.prisma

# Build the Next.js app. A dummy Postgres URL makes the app select the
# postgres adapter (matching the generated client) at build time; the real
# DATABASE_URL is injected by docker-compose at runtime.
ENV DATABASE_URL=postgresql://build:build@localhost:5432/memoney
RUN npm run build

# Entrypoint: wait for Postgres, push schema, then start
RUN printf '#!/bin/sh\nset -e\necho "==> pushing schema (waits for Postgres)"\nuntil npx prisma db push --schema prisma/schema.production.prisma; do\n  echo "Postgres not ready - retrying in 3s..."; sleep 3\ndone\necho "==> starting memoney"\nexec npm start\n' > /app/entrypoint.sh && chmod +x /app/entrypoint.sh

EXPOSE 3000
ENTRYPOINT ["/app/entrypoint.sh"]
