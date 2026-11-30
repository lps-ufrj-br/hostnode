#!/usr/bin/env bash
# hostnode/tests/test_in_docker.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Verificando sintaxe dos scripts Shell com bash -n..."
for sh_file in "${SCRIPT_DIR}"/install.sh "${SCRIPT_DIR}"/bin/hostnode "${SCRIPT_DIR}"/scripts/*.sh; do
    echo "  Checando ${sh_file}..."
    bash -n "${sh_file}"
done

echo "==> Verificando sintaxe do script Python..."
python3 -m py_compile "${SCRIPT_DIR}/scripts/02_configure_iommu.py"

echo "[OK] Todos os scripts do hostnode passaram na validação estática de sintaxe!"
