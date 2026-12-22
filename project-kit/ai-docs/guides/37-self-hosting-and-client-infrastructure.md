# 37. Self-hosting and client infrastructure

Not every client wants (or fits) Vercel Pro + Supabase Pro. Some insist on "put it on our own VPS/AWS/shared hosting", have strict India data-residency needs, or want predictable flat hosting costs for multiple small sites. Self-hosting saves subscription bills ONLY when someone actually patches, monitors, secures and backs up the server. This guide covers Docker, VPS hardening, reverse proxies, self-hosted Supabase caveats and business email DNS.

## Rules for the AI

1. Default to managed platforms (Vercel / Cloudflare / Supabase Pro) unless the client has a concrete technical, regulatory or cost reason AND an agreed person responsible for ongoing server patching and backups.
2. Check shared hosting reality before promising Next.js/Node/Angular SSR: cheap PHP/cPanel shared hosting often lacks persistent Node processes, modern Node LTS versions, WebSockets or proper build RAM.
3. Run production containers as a **non-root user**, built with multi-stage Dockerfiles, pinned base image digests/versions and a strict `.dockerignore` (never copy `.env*`, `.git`, `node_modules` or secrets into an image!).
4. Never expose Postgres (`5432`), Redis (`6379`) or internal admin ports directly to `0.0.0.0` on the public internet. Bind them to private networks / localhost behind firewall rules.
5. An unmonitored VPS without off-site encrypted backups and tested restores is a ticking time bomb — configure backups, alerts and automatic OS security updates before launch.
6. Record exact SSH access model, firewall rules, backup bucket, patch schedule and renewal owner in `HANDOVER.md`.

## Managed vs self-hosted decision

| Option | Best for | Reality check |
| --- | --- | --- |
| Vercel / Netlify + Supabase Pro | Most commercial client apps, solo/small agencies without dedicated DevOps | Fastest deploys, automatic previews/TLS/backups; seat/usage billing (`17-deployment-and-go-live.md`) |
| Cloudflare Workers / Pages | Static sites (Astro/SPA), edge APIs, budget-sensitive high-read sites | Generous free tier (100k req/day Workers); Node API quirks require testing early |
| Managed PaaS (Railway / Render / Fly.io) | Node/Docker apps, background workers, simple Postgres | Minimal ops; watch cold starts, memory pricing and backup retention |
| VPS + [Coolify](https://coolify.io/) or [Dokploy](https://dokploy.com/) | Multiple small/medium client apps on fixed monthly cost (e.g. Hetzner / DigitalOcean / AWS Lightsail) | You own OS patching, disk space, TLS renewals, DDoS defense, firewall, DB upgrades and 2 AM outages — charge a maintenance retainer! |
| Client's existing AWS / Azure / GCP | Enterprises with IT teams, VPC requirements, credits | Much higher setup time; use least-privilege IAM, IaC and billing alerts |

Never run multiple unrelated paying clients on ONE shared VPS database without strict network/credential isolation and explaining the blast radius in writing (one compromised site or full disk takes down every client at once!).

## Next.js and Angular deployment notes

- **Next.js standalone Docker:** enable `output: 'standalone'` in `next.config.*` ([Next.js self-hosting guide](https://nextjs.org/docs/app/guides/self-hosting)). Copy `.next/standalone`, `.next/static` and `public` into the slim runtime stage. Note: multi-instance self-hosted Next.js needs shared cache configuration (e.g. Redis) for ISR cache consistency and `sharp` installed for image optimization.
- **Angular:** static SPA builds serve cleanly from Cloudflare Pages / Nginx / Caddy with SPA fallback (`try_files $uri /index.html;`) and immutable cache headers on hashed JS/CSS (never cache `index.html` aggressively!). Angular SSR requires a Node runtime running the generated server bundle behind a reverse proxy.

### Multi-stage Dockerfile pattern (Next.js standalone)

```dockerfile
# Pattern to adapt — pin exact Node LTS image version and verify build output.
FROM node:22-alpine AS deps
WORKDIR /app
RUN corepack enable
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

FROM node:22-alpine AS builder
WORKDIR /app
RUN corepack enable
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN pnpm build

FROM node:22-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production
RUN addgroup -S app && adduser -S app -G app
USER app
COPY --from=builder --chown=app:app /app/.next/standalone ./
COPY --from=builder --chown=app:app /app/.next/static ./.next/static
COPY --from=builder --chown=app:app /app/public ./public
EXPOSE 3000
CMD ["node", "server.js"]
```

Include `.dockerignore` excluding `.env*`, `.git`, `node_modules`, `.next`, `tests`, `ai-docs`, and secrets.

## VPS hardening checklist

If you deploy to Linux (Ubuntu LTS recommended):

- **SSH:** key-based login only, disable password login and root SSH login (`PermitRootLogin no`, `PasswordAuthentication no`), restrict SSH port via firewall/VPN where practical, add `fail2ban`.
- **Firewall (`ufw`):** default deny incoming; allow only `80`, `443` and SSH (`22` or custom/Tailscale). Remember Docker can bypass `ufw` for published ports (`-p 5432:5432`) — bind internal services to `127.0.0.1` or internal Docker networks only!
- **Reverse proxy & TLS:** [Caddy](https://caddyserver.com/) (automatic Let's Encrypt HTTPS, clean config, HTTP->HTTPS redirect) or Nginx/Traefik. Put Cloudflare proxy (DNS + WAF + basic DDoS) in front where appropriate, with SSL/TLS mode set to **Full (strict)** — never Flexible!
- **Updates:** enable `unattended-upgrades` for OS security patches, monitor reboot-required status, and schedule monthly container/runtime rebuilds.
- **Swap & disk alerts:** add swap for small VMs (so builds don't OOM-kill Postgres), cap Docker log sizes (`max-size`, `max-file`) so logs never fill the disk to 100%, and alert at 75% disk usage!
- **Time sync:** enable NTP (`systemd-timesyncd` / `chrony`) — essential for valid JWTs, OTPs, TLS and CERT-In 2022 log synchronization (`38-sector-rules-and-regulated-industries.md`).

## Self-hosted Supabase caveats

Self-hosting Supabase via Docker is possible ([Supabase self-hosting docs](https://supabase.com/docs/guides/self-hosting)), **but know what you take on**:

- You manually manage Auth SMTP, storage backups (S3-compatible bucket), Postgres backups/WAL archiving, major version upgrades, `JWT_SECRET`/API key generation and Studio protection (put Studio behind VPN/strong auth, never open to the internet!).
- For most SMB clients, paying for Supabase Pro ($25/month) is far cheaper than paying developer hours to maintain a self-hosted cluster reliably.

## Off-site Postgres backups and restore drills

- A backup stored on the **same VPS** dies when the VPS dies or gets hit by ransomware.
- Schedule automated encrypted `pg_dump` (custom format `-Fc`) uploaded off-site (e.g. Cloudflare R2, Backblaze B2, AWS S3 in a separate account/bucket with lifecycle retention: e.g. 14 daily + 8 weekly + 12 monthly).
- Include object storage files / user uploads in the backup plan, not just SQL!
- Alert immediately on **missed** or zero-byte backups (dead-man's switch).
- **Restore drill:** actually restore a backup into a temporary scratch DB at least before launch and quarterly, timing how long it takes (record RTO/RPO in `HANDOVER.md`).

## Business email DNS vs transactional email

Keep these two cleanly separated:

| Type | Examples | DNS records |
| --- | --- | --- |
| Business inbox email | Google Workspace, Zoho Mail, Microsoft 365 | `MX` records on apex domain + vendor SPF/DKIM |
| App transactional email | Resend, Postmark, SES | Use a **subdomain** (e.g. `mail.example.com` or `notifications.example.com`) for app sending so app bounces never hurt the client's main corporate inbox reputation! |

Include one unified SPF record (max 10 DNS lookups — never create two `v=spf1` TXT records on the same host!), vendor DKIM records, and DMARC (`p=none` initially, moving toward `p=quarantine`/`p=reject` once verified).

## How to verify

- [ ] Container runs as non-root (`id` check inside container) and image contains no `.env` files or secrets (`docker history` / image scan).
- [ ] External port scan (`nmap` / cloud firewall UI) confirms only HTTP/HTTPS (and restricted SSH) are reachable publicly; Postgres/Redis/Studio are closed.
- [ ] Disk usage alerts, log rotation, NTP sync and `unattended-upgrades` are active.
- [ ] Off-site encrypted backup ran automatically and a full restore into a clean test DB succeeded (time recorded in `HANDOVER.md`).
- [ ] Cloudflare (if used) is in `Full (strict)` TLS mode; HTTP redirects to HTTPS with HSTS.
- [ ] Corporate inbox (`MX`) works independently alongside app transactional email subdomain SPF/DKIM/DMARC.
