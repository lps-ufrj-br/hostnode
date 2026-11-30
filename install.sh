#!/usr/bin/env bash
# hostnode/install.sh - Ponto de entrada do provisionamento (Zero Make / No GCC)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

if [[ $EUID -ne 0 ]]; then
   echo "[ERROR] Este script deve ser executado como root." >&2
   exit 1
fi

echo "=========================================================="
echo "  Provisionando Proxmox VE Hostnode (LPS - UFRJ)          "
echo "  Modo de execução nativo: Zero Make / Shell + Python3   "
echo "=========================================================="

if [[ -f "${SCRIPT_DIR}/config.env" ]]; then
    # shellcheck disable=SC1091
    source "${SCRIPT_DIR}/config.env"
fi

echo "==> [1/5] Verificando hardware e virtualização..."
bash "${SCRIPT_DIR}/scripts/01_check_hardware.sh"

echo "==> [2/5] Configurando IOMMU e GPU PCIe Passthrough no GRUB..."
python3 "${SCRIPT_DIR}/scripts/02_configure_iommu.py"

echo "==> [3/5] Registrando módulos VFIO em /etc/modules..."
bash "${SCRIPT_DIR}/scripts/03_configure_modules.sh"

echo "==> [4/5] Configurando Blacklist de drivers gráficos do host..."
bash "${SCRIPT_DIR}/scripts/04_configure_blacklist.sh"

echo "==> [5/5] Aplicando otimizações de sysctl do host..."
bash "${SCRIPT_DIR}/scripts/05_optimize_sysctl.sh"

echo "==> Instalando utilitário CLI /usr/local/sbin/hostnode..."
install -m 0755 "${SCRIPT_DIR}/bin/hostnode" /usr/local/sbin/hostnode

echo "=========================================================="
echo "  Instalação do Hostnode concluída com sucesso!           "
echo "  Execute 'hostnode status' para diagnosticar.            "
echo "  Reinicie o servidor para aplicar mudanças no kernel.    "
echo "=========================================================="
