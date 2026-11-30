#!/usr/bin/env python3
# hostnode/scripts/02_configure_iommu.py
"""
Script idempotente para configurar IOMMU e VFIO PCIe Passthrough no Proxmox VE.
Compatível com Python 3 puro (stdlib) - sem dependências externas.
"""
import os
import re
import subprocess
import sys
from shutil import move, copymode
from tempfile import NamedTemporaryFile


def get_cpu_vendor() -> str:
    """Detecta se o processador do host é Intel ou AMD."""
    try:
        with open("/proc/cpuinfo", "r", encoding="utf-8") as f:
            content = f.read()
            if "AuthenticAMD" in content:
                return "amd"
            elif "GenuineIntel" in content:
                return "intel"
    except Exception:
        pass
    return "intel"


def get_gpu_pci_ids() -> list:
    """
    Inspeciona 'lspci -nn' e extrai os IDs [vendor:device] de todas as GPUs
    (VGA, 3D controller e interfaces de áudio HDMI associadas).
    """
    try:
        lspci_out = subprocess.check_output(["lspci", "-nn"]).decode()
    except Exception as e:
        print(f"[WARN] Falha ao executar lspci: {e}")
        return []

    gpu_ids = set()
    pattern = re.compile(r"\[([0-9a-fA-F]{4}:[0-9a-fA-F]{4})\]")

    for line in lspci_out.splitlines():
        line_lower = line.lower()
        is_gpu = any(k in line_lower for k in ["vga compatible controller", "3d controller", "audio device"])
        is_vendor = any(v in line_lower for v in ["nvidia", "advanced micro devices", "amd/ati"])
        if is_gpu and is_vendor:
            match = pattern.search(line)
            if match:
                gpu_ids.add(match.group(1))

    return sorted(list(gpu_ids))


def update_grub(pci_ids: list, dry_run: bool = False):
    grub_path = "/etc/default/grub"
    if not os.path.exists(grub_path):
        print(f"[WARN] Arquivo {grub_path} não encontrado. Ignorando GRUB update.")
        return

    cpu_type = get_cpu_vendor()
    iommu_flag = f"{cpu_type}_iommu=on"
    vfio_ids = f"vfio-pci.ids={','.join(pci_ids)}" if pci_ids else ""

    cmdline_extra = (
        f"quiet {iommu_flag} iommu=pt pcie_acs_override=downstream,multifunction "
        f"initcall_blacklist=sysfb_init video=vesa:off {vfio_ids} "
        f"vfio_iommu_type1.allow_unsafe_interrupts=1 kvm.ignore_msrs=1 "
        f"modprobe.blacklist=radeon,nouveau,nvidia,nvidiafb,nvidia-gpu"
    ).strip()
    target_line = f'GRUB_CMDLINE_LINUX_DEFAULT="{cmdline_extra}"\n'

    print(f"[INFO] Configuração alvo do GRUB:\n  {target_line.strip()}")
    if dry_run:
        print("[DRY-RUN] Modificações não gravadas em disco.")
        return

    with open(grub_path, "r", encoding="utf-8") as f:
        lines = f.readlines()

    # Verificar se já está idêntico
    for line in lines:
        if line.strip() == target_line.strip():
            print("[OK] GRUB já está atualizado e configurado corretamente.")
            return

    updated = False
    with NamedTemporaryFile("w", delete=False) as tf:
        for line in lines:
            if line.startswith("GRUB_CMDLINE_LINUX_DEFAULT="):
                tf.write(target_line)
                updated = True
            else:
                tf.write(line)
        if not updated:
            tf.write(target_line)

    copymode(grub_path, tf.name)
    move(tf.name, grub_path)

    print("[INFO] Executando update-grub...")
    subprocess.run(["update-grub"], check=True)
    print("[OK] update-grub concluído com sucesso.")


if __name__ == "__main__":
    dry_run = os.environ.get("DRY_RUN", "false").lower() in ("true", "1")
    ids = get_gpu_pci_ids()
    print(f"[INFO] GPUs detectadas para VFIO PCIe passthrough: {ids if ids else 'Nenhuma'}")
    update_grub(ids, dry_run=dry_run)
