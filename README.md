# hostnode

![Proxmox VE](https://img.shields.io/badge/Proxmox_VE-8_%7C_9-E57000?style=flat-square&logo=proxmox&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-12_%7C_13-A81D33?style=flat-square&logo=debian&logoColor=white)
![VFIO GPU Passthrough](https://img.shields.io/badge/VFIO-GPU_Passthrough-76B900?style=flat-square&logo=nvidia&logoColor=white)
![Python 3](https://img.shields.io/badge/Python-3_stdlib-3776AB?style=flat-square&logo=python&logoColor=white)
![Makefile](https://img.shields.io/badge/Automation-Makefile-427819?style=flat-square&logo=gnu&logoColor=white)
![LPS UFRJ](https://img.shields.io/badge/LPS_/_UFRJ-Caloba_Cluster-0F3D6E?style=flat-square)

Native provisioner and diagnostic CLI for physical **Proxmox VE** hypervisors (`caloba-v01..v16`) in the **Caloba HPC Cluster (LPS / UFRJ)**.

---

## Prerequisites

Fresh **Proxmox VE** hosts do not ship with `make` installed by default. Install `make` and `git` on the physical Proxmox host as `root` before provisioning:

```bash
apt-get update && apt-get install -y make git
```

All scripts rely solely on **POSIX/Bash shell** and **Python 3 standard library** (already pre-installed on Debian / Proxmox VE — no `pip` or compiler toolchain required).

---

## What `hostnode` Configures

1. **Dynamic GPU Detection:** Identifies NVIDIA/AMD GPUs and their paired HDMI audio PCIe controllers.
2. **IOMMU & VFIO PCIe Passthrough:** Configures GRUB with `intel_iommu=on` or `amd_iommu=on`, `pcie_acs_override`, and `vfio-pci.ids=<IDs>`.
3. **VFIO Kernel Modules:** Registers `vfio`, `vfio_iommu_type1`, `vfio_pci`, and `vfio_virqfd` in `/etc/modules`.
4. **Host Driver Blacklist:** Prevents `nouveau`, `nvidia`, `radeon`, and `nvidiafb` from claiming GPUs on the host so they remain free for guest VMs.
5. **Hypervisor `sysctl` Tuning:** Tunes `vm.swappiness` and network connection tracking for KVM virtualization workloads.
6. **Persistent DNS (`make resolv`):** Locks `/etc/resolv.conf` (`chattr +i`) to internal LPS DNS (`146.164.147.2`, `search lps.ufrj.br`).
7. **Diagnostic CLI:** Installs `/usr/local/sbin/hostnode`.

---

## Repository Structure

```text
hostnode/
├── Makefile                        # Primary entrypoint: install, tools, resolv, status, test
├── config.env                      # IOMMU / ACS override & DRY_RUN settings
├── bin/
│   └── hostnode                    # Diagnostic CLI deployed to /usr/local/sbin/hostnode
├── scripts/
│   ├── install.sh                  # Full provisioning orchestrator (Steps 01-06)
│   ├── 01_check_hardware.sh        # CPU virtualization & PCIe GPU checks
│   ├── 02_configure_iommu.py       # Dynamic GRUB IOMMU & VFIO PCI ID configuration
│   ├── 03_configure_modules.sh     # VFIO kernel module registration
│   ├── 04_configure_blacklist.sh   # Host GPU driver blacklisting
│   ├── 05_optimize_sysctl.sh       # Hypervisor sysctl optimizations
│   └── 06_setup_tools.sh           # Deploys /usr/local/sbin/hostnode
└── tests/
    └── test_in_docker.sh           # Static syntax validation for Shell & Python scripts
```

---

## Configuration (`config.env`)

| Variable | Default | Description |
| :--- | :--- | :--- |
| `DRY_RUN` | `false` | Set `true` to preview GRUB/initramfs actions without modifying the host |
| `IOMMU_OVERRIDE` | `""` | Optional manual kernel IOMMU flag (leave empty for automatic Intel/AMD detection) |
| `ACS_OVERRIDE` | `downstream,multifunction` | `pcie_acs_override` setting to split IOMMU groups |

---

## Installation & Provisioning on Proxmox VE

Run on the physical Proxmox VE node as `root`:

```bash
# Install prerequisites if not present
apt-get update && apt-get install -y make git

# Clone or update /root/hostnode
if [ -d "/root/hostnode/.git" ]; then
    git -C /root/hostnode fetch --all
    git -C /root/hostnode reset --hard origin/main
else
    git clone https://github.com/lps-ufrj-br/hostnode.git /root/hostnode
fi

cd /root/hostnode
make install
```

### Makefile Targets

```bash
make help        # Display Makefile targets and hostnode CLI reference
make install     # Run full Proxmox VE hostnode setup (scripts/install.sh: 01-06)
make tools       # Install/update /usr/local/sbin/hostnode (alias: setup-tools)
make resolv      # Write and lock persistent static /etc/resolv.conf (chattr +i)
make status      # Run IOMMU/VFIO status diagnostics
make test        # Validate shell and Python script syntax
```

> Reboot the Proxmox host after `make install` so the updated GRUB kernel parameters and VFIO modules take effect.

---

## `hostnode` CLI Reference

After installation, use `/usr/local/sbin/hostnode` directly from any terminal on the host:

```bash
# Show IOMMU/DMAR kernel logs, loaded VFIO modules, and active /proc/cmdline
hostnode status

# List IOMMU groups and isolated PCIe devices
hostnode iommu-groups

# List detected GPUs (VGA/3D) and currently bound drivers (e.g., vfio-pci)
hostnode gpus

# Pull latest changes into /root/hostnode and re-run provisioning idempotently
hostnode setup
# (alias: hostnode update)
```

---

## Validation & Testing

```bash
make test
```
