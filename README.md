# AI Agent VPS & n8n Queue-Mode Starter Blueprints

Open-source Docker Compose and container-level IPv4/IPv6 egress firewall blueprints for running 24/7 autonomous coding agents (Claude Code, Codex CLI, OpenClaw) and self-hosted n8n Queue Mode on small dedicated Linux VPS nodes (4-8 vCPU, 16-32 GB RAM).

## Why This Repo Exists

Most DIY 24/7 agent setups on low-cost KVM servers fail in three predictable ways:

1. **Exposed loopback services:** Binding plain-HTTP web or webhook ports directly to `0.0.0.0` instead of `127.0.0.1` behind TLS termination.
2. **Broken or leaky container firewalls:** Flushing host `iptables` (breaking Docker bridge networking), wiping container `-t nat` rules (breaking Docker's internal `127.0.0.11` DNS resolver), or locking down IPv4 while leaving IPv6 outbound egress wide open.
3. **Silent queue loss and disk exhaustion:** Running Redis in n8n Queue Mode with default eviction instead of `--maxmemory-policy noeviction`, and skipping execution/log pruning on 50-200 GB disks.

## Architecture

```text
Internet (HTTPS 443)
        |
        v
+-------------------------------------------------------------------+
| Host Linux VPS (Reverse Proxy / TLS -> Loopback 127.0.0.1 Only)   |
|                                                                   |
|  +---------------------------+    +----------------------------+  |
|  | n8n-main (:5678 loopback) |    | n8n-webhook (:5679)        |  |
|  +-------------+-------------+    +-------------+--------------+  |
|                |                                |                 |
|                +---------------+----------------+                 |
|                                v                                  |
|                 +------------------------------+                  |
|                 | Redis 7 (noeviction, AOF)    |                  |
|                 | Queue key: bull:jobs:wait    |                  |
|                 +--------------+---------------+                  |
|                                |                                  |
|        +-----------------------+-----------------------+          |
|        v                                               v          |
|  +---------------------------+        +------------------------+  |
|  | n8n-worker (concurrency)  | <----> | PostgreSQL 16          |  |
|  +---------------------------+        +------------------------+  |
|                                                                   |
|  +-------------------------------------------------------------+  |
|  | Isolated Agent Dev Container (Non-Root User)                |  |
|  |   - iptables + ipset (hash:net) default-DROP OUTPUT         |  |
|  |   - Preserves Docker internal DNS (127.0.0.11)              |  |
|  |   - ip6tables default-DROP (blocks IPv6 egress bypass)      |  |
|  |   - Dynamically allows GitHub Meta CIDRs + model APIs only  |  |
|  +-------------------------------------------------------------+  |
+-------------------------------------------------------------------+
```

## Repository Structure

```text
.
├── claude-code-vps-starter/
│   ├── .devcontainer/
│   │   ├── Dockerfile              # Minimal runtime + iptables/ipset/jq/dnsutils
│   │   └── devcontainer.json       # Isolated non-root Dev Container config
│   └── scripts/
│       └── init-firewall.sh        # Container-scoped IPv4 ipset + IPv6 DROP firewall
└── n8n-queue-mode-kvm4/
    ├── docker-compose.yml          # n8n Queue Mode + Redis 7 (noeviction) + Postgres
    └── .env.example                # Shared N8N_ENCRYPTION_KEY & pruning guards
```

## Quickstart

### 1. Clone the Starter Blueprints

```bash
git clone https://github.com/quickstackmedia/ai-agent-vps-blueprints.git
cd ai-agent-vps-blueprints
```

### 2. Launch n8n Queue Mode (Starter Stack)

```bash
cd n8n-queue-mode-kvm4
cp .env.example .env
# Edit .env and set strong values for POSTGRES_PASSWORD and N8N_ENCRYPTION_KEY
docker compose up -d
```

Verify queue health and Redis eviction policy:

```bash
docker compose ps
docker exec -it $(docker compose ps -q redis) redis-cli CONFIG GET maxmemory-policy
# Expected output: noeviction
```

### 3. Run and Verify the Dev Container Egress Firewall

Open `claude-code-vps-starter/` inside your Dev Container runtime and execute `scripts/init-firewall.sh`. The script runs strictly inside the container network namespace (never mutating host VPS `iptables` or Docker `nat` tables) and runs a built-in verification check:

- Unapproved outbound target (`example.com`) must fail (`icmp-admin-prohibited` / timeout).
- Approved API endpoint (`[api.github.com/zen](https://api.github.com/zen)`) must return HTTP 200.
- IPv6 outbound policies are set to `DROP` by default via `ip6tables`.

## Honest Limitations (v1.0)

- **Startup DNS resolution:** `init-firewall.sh` resolves domain `A` records (such as model APIs and package registries) into the `hash:net` `ipset` at container startup. Long-lived containers talking to rotating CDN IPs need a periodic refresh cron or explicit CIDR ranges.
- **Single-node scope:** Designed for dedicated 4-8 vCPU VPS nodes behind Nginx or Caddy TLS termination, not multi-region Kubernetes clusters.
- **n8n Sustainable Use License (SUL):** Agencies running n8n for clients must deploy isolated instances on client-owned servers rather than sharing one multi-tenant Community instance across paying clients.

---

## Free Interactive 2026 TCO Calculators (No Signup)

Static client-side calculators hosted on Cloudflare Workers to model real 12-month cash flow, renewal cliffs, and token migrations:

- **AI Agent VPS Sizer (KVM 1-8):** [https://site.quickstackmedia.workers.dev](https://site.quickstackmedia.workers.dev)
- **Make vs n8n Cloud vs Self-Hosted VPS TCO:** [https://site.quickstackmedia.workers.dev/make-vs-n8n-calculator.html](https://site.quickstackmedia.workers.dev/make-vs-n8n-calculator.html)
- **OpenAI Nov 30 Shutdown & Jan 14, 2027 Migration Estimator:** [https://site.quickstackmedia.workers.dev/openai-migration-estimator.html](https://site.quickstackmedia.workers.dev/openai-migration-estimator.html)

## Optional Hardened Production Packs (v1.0 ZIP)

Everything required to run the starter queue stack and sandbox firewall is open source in this repository. For teams or agencies that want drop-in production configs, backups, monitoring, and licensing SOPs pre-wired (instant ZIP via Dodo Payments Merchant of Record):

- **Solo Production Pack (v1.0, 12 files) - $39 USD One-Time:** Hardened `postgres:16-alpine` + Redis 7 (`noeviction`) n8n Queue Mode stack, `nginx-webhook-split.conf`, non-root Claude Code sandbox (`Dockerfile` + `init-firewall.sh` IPv4 `ipset` and `ip6tables` lock, extensible via `ALLOWED_EXTRA_DOMAINS`), automated `backup-postgres-r2.sh` (`pg_dump | gzip -9` + `rclone` to Cloudflare R2), `monitoring-alerts.sh` (`/healthz/readiness`, `bull:jobs:wait`, disk alerts), and `vps-sizing-and-tco-checklist.md`.  
  [Get Solo Production Pack ($39 USD)](https://checkout.dodopayments.com/buy/pdt_0NtLZ0hiXuwj4yJ3k9FUU?quantity=1&singlePage=true)
- **Agency Production Pack (v1.0, 15 files) - $49 USD One-Time:** Everything in Solo v1.0 plus Commercial Multi-Client Deployment License (unlimited client-owned VPS servers), **n8n SUL Isolation Guide**, and **Client Handoff SOP**.  
  [Get Agency Production Pack ($49 USD)](https://checkout.dodopayments.com/buy/pdt_0NtLZLnUvhS1HEnssX3oN?quantity=1&singlePage=true)

## Benchmarks & References

- **Full Written Benchmarks:** [DEV.to](https://dev.to/quickstackmedia) | [Medium](https://medium.com/@quickstackmedia)
- **Tested Reference Infrastructure:** [Hostinger KVM VPS (n8n)](https://www.hostg.xyz/aff_c?offer_id=815&aff_id=250598&source=github&url_id=4653) | [Hostinger KVM VPS (Claude Code)](https://www.hostg.xyz/aff_c?offer_id=815&aff_id=250598&source=github&url_id=6266) (partner code `QUICKSTACK10` takes 10% off 12- or 24-month plans after clicking through) | [Make (10k Free Credits)](https://www.make.com/en/register?pc=quickstackmedia&affiliateSource=github)

*License: MIT (public starter files in this repo). Disclosure: QuickStack Media sells the optional v1.0 production packs above and may earn an affiliate commission on reference infrastructure links at no extra cost to you.*
