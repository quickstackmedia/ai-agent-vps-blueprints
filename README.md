# QuickStack Media — Production AI Agent & n8n VPS Blueprints (2026)

Hardened, copy-paste Docker & Dev Container blueprints for running 24/7 AI coding agents (**Claude Code**, **Codex CLI**, **OpenClaw**, **Hermes Agent**) and **n8n Queue Mode (Redis + PostgreSQL + pgvector)** on CPU-only Linux KVM VPS infrastructure—zero GPU bills and zero per-task SaaS bloat.

## Quick Deploy on Hostinger KVM VPS (24-Month Promo)

- **Single Agent / 50k Monthly n8n Runs (Recommended Baseline):** **KVM 4** (4 vCPU, 16 GB RAM, 200 GB NVMe — $12.99/mo 24-mo promo, renews $28.99/mo)
- **Multi-Agent / Team Stack + Local `pgvector`:** **KVM 8** (8 vCPU, 32 GB RAM, 400 GB NVMe — $25.99/mo 24-mo promo, renews $49.99/mo)

[![Deploy Claude Code on Hostinger KVM 4 / KVM 8](https://img.shields.io/badge/Deploy%20Claude%20Code-Hostinger%20KVM%204%20%2F%208-673de6?style=for-the-badge)](https://www.hostg.xyz/aff_c?offer_id=815&aff_id=250598&source=github&url_id=6266)
[![Deploy n8n Queue Mode on Hostinger KVM 4 / KVM 8](https://img.shields.io/badge/Deploy%20n8n%20Queue%20Mode-Hostinger%20KVM%204%20%2F%208-ff6d5a?style=for-the-badge)](https://www.hostg.xyz/aff_c?offer_id=815&aff_id=250598&source=github&url_id=4653)

## Included Blueprints

1. **`claude-code-vps-starter/`** — Non-root Dev Container (`node:22-bookworm-slim`) + strict IPv4/IPv6 `iptables` outbound egress firewall (`init-firewall.sh`) allowing only Anthropic API, GitHub, and npm so 24/7 autonomous coding agents cannot exfiltrate secrets or hit unauthorized endpoints.
2. **`n8n-queue-mode-kvm4/`** — Production Docker Compose stack separating `n8n-main`, `n8n-webhook`, `n8n-worker` (`--concurrency=10`, 2 replicas), Redis 7 (`--maxmemory-policy noeviction`), and PostgreSQL 16 with `pgvector` pre-installed (`EXECUTIONS_DATA_PRUNE=true`, shared `N8N_ENCRYPTION_KEY`).

## Quick Start

```bash
git clone https://github.com/quickstackmedia/ai-agent-vps-blueprints.git
cd ai-agent-vps-blueprints/n8n-queue-mode-kvm4
cp .env.example .env
# Edit .env with strong 32-byte secrets (openssl rand -hex 32)
docker compose up -d
```

## Benchmarks & Full Engineering Guides

- Full TCO benchmarks & migration guides: [dev.to/quickstackmedia](https://dev.to/quickstackmedia)
- Canonical Medium mirror: [medium.com/@quickstackmedia](https://medium.com/@quickstackmedia)

*Disclosure: Hostinger links above are affiliate links. QuickStack Media may earn a commission at no extra cost to you.*
