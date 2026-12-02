#!/usr/bin/env bash
set -euo pipefail

# Default-deny outbound egress firewall for 24/7 autonomous coding agents
ALLOWED_DOMAINS=(
  "api.anthropic.com"
  "api.github.com"
  "github.com"
  "registry.npmjs.org"
)

iptables -F OUTPUT
ipset create allowed_egress hash:ip -exist
ipset flush allowed_egress

for domain in "${ALLOWED_DOMAINS[@]}"; do
  for ip in $(dig +short A "$domain" | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' || true); do
    ipset add allowed_egress "$ip" -exist
  done
done

iptables -A OUTPUT -o lo -j ACCEPT
iptables -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A OUTPUT -p udp --dport 53 -j ACCEPT
iptables -A OUTPUT -p tcp --dport 53 -j ACCEPT
iptables -A OUTPUT -m set --match-set allowed_egress dst -p tcp --dport 443 -j ACCEPT
iptables -A OUTPUT -j REJECT --reject-with icmp-admin-prohibited

# Block IPv6 outbound egress so dual-stack VPS hosts cannot bypass IPv4 allowlists
if command -v ip6tables >/dev/null 2>&1; then
  ip6tables -F OUTPUT 2>/dev/null || true
  ip6tables -A OUTPUT -o lo -j ACCEPT 2>/dev/null || true
  ip6tables -A OUTPUT -j REJECT 2>/dev/null || true
fi

echo "[QuickStack Firewall] Egress locked to allowlisted AI & Git endpoints."
