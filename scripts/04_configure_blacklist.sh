#!/usr/bin/env bash
# hostnode/scripts/04_configure_blacklist.sh
set -euo pipefail

BLACKLIST_FILE="/etc/modprobe.d/pve-blacklist.conf"
VFIO_CONF="/etc/modprobe.d/vfio.conf"

echo "==> Configurando blacklist de drivers gráficos para impedir bind no host..."

cat << 'EOF' > "${BLACKLIST_FILE}"
# Managed by hostnode - LPS/UFRJ
# Impede que os drivers gráficos carreguem no host físico para permitir passthrough às VMs
blacklist nouveau
blacklist nvidia
blacklist nvidiafb
blacklist nvidia-gpu
blacklist radeon
EOF
echo "  [OK] Gravado ${BLACKLIST_FILE}."

echo "==> Configurando opções do VFIO em ${VFIO_CONF}..."
cat << 'EOF' > "${VFIO_CONF}"
# Managed by hostnode - LPS/UFRJ
options vfio_iommu_type1 allow_unsafe_interrupts=1
options kvm ignore_msrs=1 report_ignored_msrs=0
EOF
echo "  [OK] Gravado ${VFIO_CONF}."

if command -v update-initramfs >/dev/null 2>&1; then
    echo "==> Atualizando initramfs..."
    update-initramfs -u -k all
fi
