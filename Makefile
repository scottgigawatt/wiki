#
# Copyright 2025-2026 Scott Gigawatt
#
# SPDX-License-Identifier: Apache-2.0
#
# Makefile: Build and preview the Celestial Codex documentation.
#

#
# Use the Compose plugin and the same Python release as the publishing workflow.
#
COMPOSE ?= docker compose
DOCS_PYTHON ?= python3.15
DOCS_VENV ?= .venv-docs
DOCS_BIN := $(DOCS_VENV)/bin
DOCS_STAMP := $(DOCS_VENV)/.installed

.DEFAULT_GOAL := help
.PHONY: all build build-depends clean docs docs-serve down help logs open run start up

#
# help: List the Docker and local documentation commands.
#
help:
	@echo "make docs         Build the site with validation enabled"
	@echo "make docs-serve   Preview the site locally with Python"
	@echo "make build        Build the Docker preview image"
	@echo "make start        Start the Docker preview in the background"
	@echo "make down         Stop and remove the preview container"
	@echo "make logs         Follow the Docker preview logs"
	@echo "make open         Open the Docker preview on macOS"

#
# Install the shared Python dependencies whenever their lock input changes.
#
$(DOCS_STAMP): requirements.txt
	$(DOCS_PYTHON) -m venv "$(DOCS_VENV)"
	"$(DOCS_BIN)/python" -m pip install --require-hashes --only-binary=:all: --requirement requirements.txt
	@touch "$@"

#
# docs: Render the static site and fail on build warnings.
#
docs: $(DOCS_STAMP)
	"$(DOCS_BIN)/zensical" build --clean

#
# docs-serve: Preview local changes without Docker.
#
docs-serve: $(DOCS_STAMP)
	"$(DOCS_BIN)/zensical" serve

#
# build-depends: Check that Docker Compose is available.
#
build-depends:
	@$(COMPOSE) version >/dev/null

#
# build: Build the Docker preview image.
#
build: build-depends
	$(COMPOSE) build zensical

#
# up: Build and start the live-reload server.
#
up: build-depends
	$(COMPOSE) up --build --detach zensical

#
# down: Stop and remove the preview project.
#
down: build-depends
	$(COMPOSE) down

#
# logs: Follow the running preview server.
#
logs:
	$(COMPOSE) logs --follow zensical

#
# open: Read the mapped host port and open the wiki in the default macOS browser.
#
open:
	@address="$$( $(COMPOSE) port zensical 8000 )" && open "http://localhost:$${address##*:}/wiki/"

#
# Keep the documented Docker entry points and their existing aliases.
#
all start: up

clean: down

run: up
	@$(MAKE) open
	@$(MAKE) logs
