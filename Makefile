.PHONY: all install resolv test help

PREFIX ?= /usr/local

all: help

help:
	@echo "Usage: make [install|resolv|test]"

install:
	@bash install.sh $(PREFIX)

resolv:
	@if [ "$$(id -u)" -ne 0 ]; then \
		echo "[-] Error: 'make resolv' must be run as root (or with sudo)."; \
		exit 1; \
	fi
	@systemctl stop systemd-resolved systemd-networkd NetworkManager dhcpcd 2>/dev/null || true
	@systemctl disable systemd-resolved systemd-networkd NetworkManager dhcpcd 2>/dev/null || true
	@[ -L /etc/resolv.conf ] && rm -f /etc/resolv.conf || true
	@printf "search lps.ufrj.br\nnameserver 146.164.147.2\nnameserver 8.8.8.8\nnameserver 1.1.1.1\n" > /etc/resolv.conf
	@chmod 0644 /etc/resolv.conf
	@echo "[✔] Persistent /etc/resolv.conf configured."

test:
	@bash tests/test_in_docker.sh
