#!/usr/bin/env bash
# hostnode/scripts/03_configure_modules.sh
set -euo pipefail

MODULES_FILE="/etc/modules"
REQUIRED_MODULES=(
    "vfio"
    "vfio_iommu_type1"
    "vfio_pci"
    "vfio_virqfd"
)

echo "==> Configurando módulos VFIO em ${MODULES_FILE}..."

if [[ ! -f "${MODULES_FILE}" ]]; then
    touch "${MODULES_FILE}"
fi

for mod in "${REQUIRED_MODULES[@]}"; do
    if grep -q -E "^[[:space:]]*${mod}([[:space:]]|$)" "${MODULES_FILE}"; then
        echo "  [OK] Módulo '${mod}' já presente."
    else
        echo "${mod}" >> "${MODULES_FILE}"
        echo "  [ADD] Módulo '${mod}' adicionado a ${MODULES_FILE}."
    fi
done

if command -v update-initramfs >/dev/null 2>&1; then
    echo "==> Atualizando initramfs..."
    update-initramfs -u -k all
fi
