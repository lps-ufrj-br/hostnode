# hostnode

Agente e provisionador nativo para hypervisors físicos **Proxmox VE** (Debian / Proxmox VE 8/9) no cluster Caloba (LPS - UFRJ).

## 🚀 Filosofia de Design: Zero Make
Servidores Proxmox VE em produção não trazem ferramentas de compilação instaladas por padrão (`make`, `gcc`, `build-essential`). O **`hostnode`** é 100% autossuficiente e funciona exclusivamente com:
- **POSIX Shell Scripts (`install.sh`, `scripts/*.sh`)**
- **Python 3 nativo** (biblioteca padrão pré-instalada na base Debian/Proxmox)

---

## 🛠️ O que o `hostnode` configura
1. **Detecção Dinâmica de GPUs**: Identifica placas NVIDIA/AMD e seus controladores de áudio HDMI.
2. **IOMMU & VFIO PCIe Passthrough**: Configura o GRUB com `intel_iommu=on` ou `amd_iommu=on`, `pcie_acs_override` e `vfio-pci.ids=<IDs>`.
3. **Módulos do Kernel**: Registra `vfio`, `vfio_iommu_type1`, `vfio_pci` e `vfio_virqfd` em `/etc/modules`.
4. **Blacklist do Host**: Impede que os drivers `nouveau`, `nvidia`, `radeon` e `nvidiafb` capturem as placas no host, liberando-as para as VMs convidadas.
5. **Sysctl & Otimizações**: Ajusta `vm.swappiness` e tracking de conexões de rede para o hypervisor.
6. **CLI de Diagnóstico**: Instala `/usr/local/sbin/hostnode`.

---

## 💻 Instalação / Provisionamento no Proxmox

No terminal do nó Proxmox físico como `root`:

```bash
# Se ainda não existe, clone; se já existe, atualize com a versão mais recente
if [ -d "/root/hostnode/.git" ]; then
    echo "hostnode já existe, puxando versão mais recente..."
    git -C /root/hostnode fetch --all
    git -C /root/hostnode reset --hard origin/main
else
    git clone https://github.com/lps-ufrj-br/hostnode.git /root/hostnode
fi

cd /root/hostnode
bash install.sh
```

---

## 🔍 Utilitário de Linha de Comando `hostnode`

Após a instalação, use o comando `hostnode`:

```bash
# Diagnóstico de IOMMU e módulos VFIO
hostnode status

# Listar grupos IOMMU e dispositivos isolados
hostnode iommu-groups

# Ver placas de vídeo e drivers atrelados
hostnode gpus

# Reexecutar setup de forma idempotente
hostnode setup
```
