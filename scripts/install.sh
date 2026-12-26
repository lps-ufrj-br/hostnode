#!/usr/bin/env bash
# ==============================================================================
# LPS / UFRJ - hostnode/scripts/install.sh
# Full Proxmox VE Physical Hypervisor Provisioning (Steps 01-06)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "${SCRIPT_DIR}")"
cd "${REPO_DIR}"

if [[ $EUID -ne 0 ]]; then
   echo "[ERROR] This script must be executed as root (or via sudo)." >&2
   exit 1
fi

echo "=========================================================="
echo "  Provisioning Proxmox VE Hostnode (LPS / UFRJ)           "
echo "  IOMMU, VFIO GPU Passthrough & Hypervisor Tuning         "
echo "=========================================================="

if [[ -f "${REPO_DIR}/config.env" ]]; then
    # shellcheck disable=SC1091
    source "${REPO_DIR}/config.env"
fi

echo "==> [1/6] Checking hardware and virtualization capabilities..."
bash "${SCRIPT_DIR}/01_check_hardware.sh"

echo "==> [2/6] Configuring IOMMU and GPU PCIe Passthrough in GRUB..."
python3 "${SCRIPT_DIR}/02_configure_iommu.py"

echo "==> [3/6] Registering VFIO kernel modules in /etc/modules..."
bash "${SCRIPT_DIR}/03_configure_modules.sh"

echo "==> [4/6] Blacklisting host GPU drivers..."
bash "${SCRIPT_DIR}/04_configure_blacklist.sh"

echo "==> [5/6] Applying hypervisor sysctl optimizations..."
bash "${SCRIPT_DIR}/05_optimize_sysctl.sh"

echo "==> [6/6] Installing hostnode CLI via scripts/06_setup_tools.sh..."
bash "${SCRIPT_DIR}/06_setup_tools.sh"

echo "=========================================================="
echo "  Hostnode installation completed successfully!           "
echo "  Run 'hostnode status' to verify diagnostics.            "
echo "  Reboot the server to apply kernel/GRUB changes.         "
echo "=========================================================="
