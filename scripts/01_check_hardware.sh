#!/usr/bin/env bash
# hostnode/scripts/01_check_hardware.sh
set -euo pipefail

echo "==> Verificando suporte de hardware para virtualização e IOMMU..."

# 1. Verificar flags de CPU
if grep -E -q '(vmx|svm)' /proc/cpuinfo 2>/dev/null; then
    echo "  [OK] Suporte a virtualização por hardware detectado (VT-x / AMD-V)."
else
    echo "  [WARN] Suporte a VT-x / AMD-V não detectado em /proc/cpuinfo (BIOS pode estar desabilitada)."
fi

# 2. Verificar se IOMMU já está ativo no dmesg
if dmesg 2>/dev/null | grep -E -i -q '(DMAR|IOMMU|AMD-Vi)'; then
    echo "  [OK] IOMMU / DMAR detectado nos logs do kernel."
else
    echo "  [INFO] IOMMU ainda não detectado ativo no kernel (necessário reboot pós-configuração)."
fi

# 3. Listar controladores PCI relevantes
echo "==> Verificando GPUs e controladoras instaladas:"
lspci -nn | grep -E -i '(vga|3d|display)' || echo "  [INFO] Nenhuma GPU dedicada detectada via lspci."
