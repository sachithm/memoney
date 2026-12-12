This is a [Next.js](https://nextjs.org) project bootstrapped with [`create-next-app`](https://nextjs.org/docs/app/api-reference/cli/create-next-app).

## Getting Started

First, run the development server:

```bash
npm run dev
# or
yarn dev
# or
pnpm dev
# or
bun dev
```

Open [http://localhost:3000](http://localhost:3000) with your browser to see the result.

You can start editing the page by modifying `app/page.tsx`. The page auto-updates as you edit the file.

This project uses [`next/font`](https://nextjs.org/docs/app/building-your-application/optimizing/fonts) to automatically optimize and load [Geist](https://vercel.com/font), a new font family for Vercel.

## Learn More

To learn more about Next.js, take a look at the following resources:

- [Next.js Documentation](https://nextjs.org/docs) - learn about Next.js features and API.
- [Learn Next.js](https://nextjs.org/learn) - an interactive Next.js tutorial.

You can check out [the Next.js GitHub repository](https://github.com/vercel/next.js) - your feedback and contributions are welcome!

## Deployment

The live deployment runs on a shared **Hetzner CAX11 ARM64 VPS** as Docker +
Compose services behind a **Caddy** reverse proxy (automatic HTTPS), with
**Postgres in a container**. It is served at `https://money.sachithm.com`.

Orchestration lives in the separate **`sachithm-deploy`** repo (deploy dir
`/opt/sachithm` on the server) — its `AGENTS.md` is the source of truth for
infrastructure. This repo only provides the app source and its `Dockerfile`.

- **Build:** `npm run build` inside the image (`Dockerfile`). The Dockerfile sets
  a dummy `DATABASE_URL` so the build selects the Postgres adapter; the real URL
  is injected by compose at runtime.
- **Startup:** the entrypoint runs `prisma db push` (waits for Postgres) then
  `npm start`.
- **Deploy/update:** build on the server (it is ARM64), then restart:

  ```bash
  cd /opt/sachithm
  docker compose build memoney
  docker compose up -d
  docker compose logs -f memoney
  ```

See `.env.example` for the full list of environment variables. Real values live
in `/opt/sachithm/.env` on the server (never committed).
