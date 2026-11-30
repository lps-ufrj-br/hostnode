#!/usr/bin/env bash
# hostnode/scripts/05_optimize_sysctl.sh
set -euo pipefail

SYSCTL_CONF="/etc/sysctl.d/99-hostnode-pve.conf"

echo "==> Aplicando ajustes de performance sysctl do Proxmox host..."

cat << 'EOF' > "${SYSCTL_CONF}"
# Managed by hostnode - LPS/UFRJ
# Reduz o uso agressivo de swap em hosts de virtualização
vm.swappiness = 10

# Aumenta limites de tracking de conexão para bridges Proxmox
net.netfilter.nf_conntrack_max = 524288

# Permite conexões de alta vazão
net.core.somaxconn = 4096
net.ipv4.ip_forward = 1
EOF

echo "  [OK] Gravado ${SYSCTL_CONF}."

if command -v sysctl >/dev/null 2>&1; then
    sysctl --system >/dev/null 2>&1 || true
fi
