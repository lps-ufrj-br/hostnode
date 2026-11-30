.PHONY: all install test help

PREFIX ?= /usr/local

all: help

help:
	@echo "Usage: make [install|test]"

install:
	@bash install.sh $(PREFIX)

test:
	@bash tests/test_in_docker.sh
