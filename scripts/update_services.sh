#!/usr/bin/env bash
# ==============================================================================
# LPS / UFRJ - hostnode/scripts/update_services.sh
# Safe non-disruptive production update for Proxmox VE physical hypervisors:
#   - Re-applies runtime sysctl tuning (scripts/05_optimize_sysctl.sh)
#   - Updates /usr/local/sbin/hostnode CLI (scripts/06_setup_tools.sh)
# Never modifies GRUB/IOMMU, VFIO modules, GPU blacklists, initramfs, or reboots.
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="$(dirname "$SCRIPT_DIR")"

if [[ $EUID -ne 0 ]]; then
    echo "❌ Error: This script must be executed as root (or via sudo)." >&2
    exit 1
fi

echo "=============================================================================="
echo "🔄 Updating Proxmox VE Hostnode sysctl tuning & CLI (Non-Disruptive)"
echo "=============================================================================="

# 1. Optional git pull (skipped when invoked by `play tools update`)
if [[ "${SKIP_GIT_PULL:-0}" != "1" ]] && [[ -d "$WORK_DIR/.git" ]]; then
    echo "📥 Pulling latest changes from origin..."
    git -C "$WORK_DIR" pull --ff-only || true
fi

# 2. Re-apply runtime hypervisor sysctl optimizations
if [[ -f "$SCRIPT_DIR/05_optimize_sysctl.sh" ]]; then
    bash "$SCRIPT_DIR/05_optimize_sysctl.sh"
fi

# 3. Refresh /usr/local/sbin/hostnode CLI
if [[ -f "$SCRIPT_DIR/06_setup_tools.sh" ]]; then
    bash "$SCRIPT_DIR/06_setup_tools.sh"
fi

echo "✅ Hostnode updated safely (no GRUB/VFIO changes and no reboot required)!"
