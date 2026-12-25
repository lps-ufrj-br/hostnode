.PHONY: all install setup-tools resolv test help

PREFIX ?= /usr/local

all: help

help:
	@echo "Usage: make [install|setup-tools|resolv|test]"

install:
	@bash install.sh $(PREFIX)

setup-tools:
	@if [ "$$(id -u)" -ne 0 ]; then \
		echo "[-] Error: 'make setup-tools' must be run as root (or with sudo)."; \
		exit 1; \
	fi
	@bash scripts/06_setup_tools.sh

resolv:
	@if [ "$$(id -u)" -ne 0 ]; then \
		echo "[-] Error: 'make resolv' must be run as root (or with sudo)."; \
		exit 1; \
	fi
	@systemctl stop systemd-resolved systemd-networkd NetworkManager dhcpcd 2>/dev/null || true
	@systemctl disable systemd-resolved systemd-networkd NetworkManager dhcpcd 2>/dev/null || true
	@if [ -f /etc/dhcpcd.conf ] && ! grep -q "^nohook resolv.conf" /etc/dhcpcd.conf; then echo "nohook resolv.conf" >> /etc/dhcpcd.conf; fi
	@chattr -i /etc/resolv.conf 2>/dev/null || true
	@[ -L /etc/resolv.conf ] && rm -f /etc/resolv.conf || true
	@printf "search lps.ufrj.br\nnameserver 146.164.147.2\nnameserver 8.8.8.8\nnameserver 1.1.1.1\n" > /etc/resolv.conf
	@chmod 0644 /etc/resolv.conf
	@chattr +i /etc/resolv.conf 2>/dev/null || true
	@echo "[✔] Persistent /etc/resolv.conf configured and locked (chattr +i)."

test:
	@bash tests/test_in_docker.sh
