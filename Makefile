# ==============================================================================
# LPS / UFRJ - Makefile for Proxmox VE Hostnode (IOMMU & VFIO GPU Passthrough)
# ==============================================================================
.DEFAULT_GOAL := help

SHELL := /bin/bash
PREFIX ?= /usr/local

C_RESET  := \033[0m
C_RED    := \033[31m
C_BLUE   := \033[34m
C_PURPLE := \033[35m
C_CYAN   := \033[36m
C_YELLOW := \033[33m

.PHONY: all help check-root install update tools setup-tools resolv status test

all: help

help: ## Display Makefile targets and hostnode CLI reference
	@echo "=============================================================================="
	@echo "🖥️  LPS / UFRJ — Proxmox VE Hostnode (IOMMU & VFIO GPU Passthrough)"
	@echo "=============================================================================="
	@echo "🚀 Setup & Provisioning (Makefile):"
	@printf "  $(C_CYAN)%-16s$(C_RESET) %s\n" "make install" "Run full Proxmox hostnode setup (scripts/install.sh: 01-06)"
	@printf "  $(C_CYAN)%-16s$(C_RESET) %s\n" "make update" "Safe non-disruptive update (sysctl tuning & hostnode CLI only)"
	@printf "  $(C_CYAN)%-16s$(C_RESET) %s\n" "make tools" "Install/update /usr/local/sbin/hostnode (alias: setup-tools)"
	@printf "  $(C_BLUE)%-16s$(C_RESET) %s\n" "make resolv" "Write and lock persistent static /etc/resolv.conf (chattr +i)"
	@printf "  $(C_BLUE)%-16s$(C_RESET) %s\n" "make status" "Run hostnode IOMMU/VFIO status diagnostics"
	@printf "  $(C_PURPLE)%-16s$(C_RESET) %s\n" "make test" "Validate shell and Python scripts syntax"
	@echo ""
	@echo "🛠️  Hostnode CLI Commands (/usr/local/sbin/hostnode):"
	@printf "  $(C_YELLOW)%-22s$(C_RESET) %s\n" "hostnode status" "Show IOMMU/DMAR logs, loaded VFIO modules & kernel cmdline"
	@printf "  $(C_YELLOW)%-22s$(C_RESET) %s\n" "hostnode iommu-groups" "List IOMMU groups and isolated PCIe devices"
	@printf "  $(C_YELLOW)%-22s$(C_RESET) %s\n" "hostnode gpus" "List detected GPUs (VGA/3D) and currently bound drivers"
	@printf "  $(C_YELLOW)%-22s$(C_RESET) %s\n" "hostnode setup" "Update /root/hostnode from origin/main and re-run install"
	@printf "  $(C_YELLOW)%-22s$(C_RESET) %s\n" "hostnode update" "Alias for 'hostnode setup'"
	@echo "=============================================================================="

check-root:
	@if [ "$$(id -u)" -ne 0 ]; then \
		echo -e "$(C_RED)❌ Error: This target must be executed as root (or via sudo).$(C_RESET)"; \
		exit 1; \
	fi

install: check-root ## Run full Proxmox VE hostnode provisioning (01-06)
	@bash scripts/install.sh $(PREFIX)

update: check-root ## Safe non-disruptive production update (sysctl & hostnode CLI)
	@bash scripts/update_services.sh

tools setup-tools: check-root ## Install/update /usr/local/sbin/hostnode
	@bash scripts/06_setup_tools.sh

resolv: check-root ## Write and lock persistent static /etc/resolv.conf (chattr +i)
	@systemctl stop systemd-resolved systemd-networkd NetworkManager dhcpcd 2>/dev/null || true
	@systemctl disable systemd-resolved systemd-networkd NetworkManager dhcpcd 2>/dev/null || true
	@if [ -f /etc/dhcpcd.conf ] && ! grep -q "^nohook resolv.conf" /etc/dhcpcd.conf; then echo "nohook resolv.conf" >> /etc/dhcpcd.conf; fi
	@chattr -i /etc/resolv.conf 2>/dev/null || true
	@[ -L /etc/resolv.conf ] && rm -f /etc/resolv.conf || true
	@printf "search lps.ufrj.br\nnameserver 146.164.147.2\nnameserver 8.8.8.8\nnameserver 1.1.1.1\n" > /etc/resolv.conf
	@chmod 0644 /etc/resolv.conf
	@chattr +i /etc/resolv.conf 2>/dev/null || true
	@echo "[✔] Persistent /etc/resolv.conf configured and locked (chattr +i)."

status: ## Run hostnode IOMMU/VFIO status diagnostics
	@if [ -x /usr/local/sbin/hostnode ]; then \
		/usr/local/sbin/hostnode status; \
	else \
		bash bin/hostnode status; \
	fi

test: ## Validate shell and Python script syntax
	@bash tests/test_in_docker.sh
