#
# Copyright 2026-2027 Scott Gigawatt
#
# SPDX-License-Identifier: Apache-2.0
#
# Makefile: Automation for building, previewing, validating, and running
#           Celestial Codex through its Docker Compose application.
#

#
# Makefile target names.
#
ALL               = all
BUILD             = build
BUILD_DEPENDS     = build-depends
BUILD_PLATFORMS   = build-platforms
CHECK_ENV         = check-env
CLEAN_ARTIFACTS   = clean-artifacts
CONFIG            = config
DOWN              = down
ENV               = env
HELP              = help
LINT              = lint
LOGS              = logs
MARKDOWN          = markdown
PRINT_CONFIG      = print-config
PRINT_ENV         = print-env
RUN               = run
DOCS_SERVE        = docs-serve
DOCS              = docs
DOCS_PYTHON       = docs-python
DOCS_SERVE_PYTHON = docs-serve-python
OPEN              = open
START             = start
STOP              = stop
UP                = up
UP_BUILD          = up-build

TARGETS= \
	$(ALL) \
	$(BUILD) \
	$(BUILD_DEPENDS) \
	$(BUILD_PLATFORMS) \
	$(CHECK_ENV) \
	$(CLEAN_ARTIFACTS) \
	$(CONFIG) \
	$(DOWN) \
	$(ENV) \
	$(HELP) \
	$(LINT) \
	$(LOGS) \
	$(MARKDOWN) \
	$(PRINT_CONFIG) \
	$(PRINT_ENV) \
	$(RUN) \
	$(DOCS_SERVE) \
	$(DOCS) \
	$(DOCS_PYTHON) \
	$(DOCS_SERVE_PYTHON) \
	$(OPEN) \
	$(START) \
	$(STOP) \
	$(UP) \
	$(UP_BUILD)

#
# Native Python rendering with the same toolchain as CI.
#
DOCS_PYTHON_BIN ?= python3.15
DOCS_VENV      ?= .venv-docs
DOCS_BIN       := $(DOCS_VENV)/bin
DOCS_STAMP     := $(DOCS_VENV)/.installed

#
# Environment file paths.
#
ENV_FILE         ?= .env
EXAMPLE_ENV_FILE ?= example.env

#
# Docker Compose files, services, and reusable command options.
#
COMPOSE_FILE               ?= docker-compose.yml
COMPOSE_BUILD_FILE         ?= docker-compose.build.yml
COMPOSE_ENV_FILE           ?= $(if $(wildcard $(ENV_FILE)),$(ENV_FILE),$(EXAMPLE_ENV_FILE))
COMPOSE_AUTHOR_ENV_FILE    ?= $(if $(wildcard $(ENV_FILE)),$(ENV_FILE),$(EXAMPLE_ENV_FILE))
COMPOSE_PROJECT_OPTIONS    ?= --env-file "$(COMPOSE_ENV_FILE)" --file "$(COMPOSE_FILE)"
COMPOSE_BUILD_OPTIONS_FILE ?= --file "$(COMPOSE_BUILD_FILE)"
COMPOSE_AUTHOR_OPTIONS     ?= --env-file "$(COMPOSE_AUTHOR_ENV_FILE)" --file "$(COMPOSE_FILE)" $(COMPOSE_BUILD_OPTIONS_FILE)
COMPOSE_BUILD_OPTIONS      ?= --pull --no-cache
COMPOSE_AUTHOR_RUN_OPTIONS ?= --rm --build --service-ports
COMPOSE_SITE_RUN_OPTIONS   ?= --rm --build
COMPOSE_UP_OPTIONS         ?= --detach --no-build --pull never
COMPOSE_DOWN_OPTIONS       ?= --remove-orphans
COMPOSE_LOGS_OPTIONS       ?= --follow
COMPOSE_CONFIG_OPTIONS     ?=
COMPOSE_ENV_OPTIONS        ?= --environment

WIKI_SERVICE      ?= wiki
AUTHORING_SERVICE ?= authoring
SITE_SERVICE      ?= site

#
# Static site and authoring settings passed to the Compose tool services.
#
SITE_OUTPUT_PATH ?= site
DOCS_AUTHOR_PORT ?= $(if $(ZENSICAL_PORT),$(ZENSICAL_PORT),8800)

#
# Multi-architecture validation settings. Buildx remains responsible for this
# cache-only build because a local Docker image store cannot load one image for
# three platforms. The build arguments mirror the Compose build model.
#
DOCKERFILE                  ?= docker/Dockerfile
DOCKER_BUILD_CONTEXT        ?= .
BUILDX_BUILD_OPTIONS        ?= --pull --no-cache
BUILDX_PLATFORM_OPTIONS     ?= --platform linux/amd64,linux/arm64,linux/arm/v7
BUILDX_OUTPUT_OPTIONS       ?= --output type=cacheonly
BUILDX_TAG_OPTIONS          ?= --tag ghcr.io/scottgigawatt/wiki:multiarch-local
BUILDX_FILE_OPTIONS         ?= --file $(DOCKERFILE)
BUILDX_BUILD_ARG_OPTIONS    ?= \
	--build-arg DOCS_PYTHON_IMAGE="$${DOCS_PYTHON_IMAGE:-python}" \
	--build-arg DOCS_PYTHON_TAG="$${DOCS_PYTHON_TAG:-3.15.3-slim-trixie@sha256:3d798c82cc312c95993cb79b1b22b02c838fc5fa6f43beb5cffe75d067cadc4e}" \
	--build-arg ALPINE_TAG="$${ALPINE_TAG:-3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc}"

#
# Docker Compose command compatible with 'docker compose' (v2) and
# 'docker-compose' (v1).
#
DOCKER_COMPOSE := $(shell \
	if docker compose version >/dev/null 2>&1; then \
		echo "docker compose"; \
	elif command -v docker-compose >/dev/null 2>&1; then \
		echo "docker-compose"; \
	else \
		echo ""; \
	fi)

#
# Build and lint dependencies.
#
DEPENDENCIES      = docker
LINT_DEPENDENCIES = pre-commit

#
# Help line formatting function.
#
define help_line
	@printf "  %-22s %s\n" "$(1)" "$(2)"
endef

#
# Verify Docker Compose availability while parsing the Makefile.
#
ifeq ($(DOCKER_COMPOSE),)
    $(error "Neither 'docker compose' nor 'docker-compose' is available. \
        Please install Docker Compose.")
endif

#
# Targets that are not files run every time they are called or required.
#
.PHONY: $(TARGETS)
.DEFAULT_GOAL := help

#
# $(ALL): Display the safe target index.
#
# Dependencies:
#   $(HELP) - List local authoring, validation, and deployment commands.
#
$(ALL): $(HELP)

#
# $(BUILD_DEPENDS): Ensure Docker and Docker Compose are installed.
#
$(BUILD_DEPENDS):
	$(foreach exe,$(DEPENDENCIES), \
		$(if $(shell which $(exe) 2> /dev/null),,$(error "No $(exe) in PATH")))
	@$(DOCKER_COMPOSE) version >/dev/null 2>&1 || { \
		echo "Docker Compose is not available."; \
		echo "Install docker compose or docker-compose."; \
		exit 1; \
	}

#
# $(CHECK_ENV): Ensure the deployment environment file exists.
#
$(CHECK_ENV):
	@if [ ! -f "$(ENV_FILE)" ]; then \
		echo "\nNo $(ENV_FILE) found."; \
		echo "Copy $(EXAMPLE_ENV_FILE) to $(ENV_FILE), then update the"; \
		echo "Celestial Codex image, port, and resource settings."; \
		echo "Run: cp $(EXAMPLE_ENV_FILE) $(ENV_FILE)"; \
		exit 1; \
	fi

#
# $(BUILD): Build the production image defined by the Compose application.
#
# Dependencies:
#   $(BUILD_DEPENDS) - Ensure Docker and Docker Compose are installed.
#
$(BUILD): $(BUILD_DEPENDS)
	@echo "\nBuilding the Celestial Codex image."
	$(DOCKER_COMPOSE) $(COMPOSE_PROJECT_OPTIONS) $(COMPOSE_BUILD_OPTIONS_FILE) build \
		$(COMPOSE_BUILD_OPTIONS) \
		$(WIKI_SERVICE)

#
# $(BUILD_PLATFORMS): Verify all published platforms with a cache-only build.
#
# Dependencies:
#   $(BUILD_DEPENDS) - Ensure Docker and Docker Compose are installed.
#
$(BUILD_PLATFORMS): $(BUILD_DEPENDS)
	@echo "\nVerifying multi-architecture builds for amd64, arm64, and arm/v7."
	@set -a; \
	. "$(abspath $(COMPOSE_ENV_FILE))"; \
	set +a; \
	docker buildx build \
		$(BUILDX_BUILD_OPTIONS) \
		$(BUILDX_PLATFORM_OPTIONS) \
		$(BUILDX_OUTPUT_OPTIONS) \
		$(BUILDX_TAG_OPTIONS) \
		$(BUILDX_FILE_OPTIONS) \
		$(BUILDX_BUILD_ARG_OPTIONS) \
		$(DOCKER_BUILD_CONTEXT)

#
# $(DOCS): Export the strict static site through a one-shot Compose service.
#
# Dependencies:
#   $(BUILD_DEPENDS) - Ensure Docker and Docker Compose are installed.
#
$(DOCS): $(BUILD_DEPENDS)
	@echo "\nRendering the static Celestial Codex site."
	@mkdir -p -- "$(SITE_OUTPUT_PATH)"
	SITE_OUTPUT_PATH="$(SITE_OUTPUT_PATH)" DOCS_UID="$$(id -u)" DOCS_GID="$$(id -g)" \
		$(DOCKER_COMPOSE) $(COMPOSE_AUTHOR_OPTIONS) run \
		$(COMPOSE_SITE_RUN_OPTIONS) \
		$(SITE_SERVICE)

#
# Prepare the pinned native Zensical environment.
#
$(DOCS_STAMP): requirements.txt
	$(DOCS_PYTHON_BIN) -m venv "$(DOCS_VENV)"
	"$(DOCS_BIN)/python" -m pip install --require-hashes --only-binary=:all: --requirement requirements.txt
	@touch "$@"

#
# $(DOCS_PYTHON): Build the strict documentation site with Git metadata.
#
# Dependencies:
#   $(DOCS_STAMP) - Install the hash-verified documentation environment.
#
$(DOCS_PYTHON): $(DOCS_STAMP)
	"$(DOCS_BIN)/zensical" build --clean

#
# $(DOCS_SERVE_PYTHON): Preview the wiki natively with Git metadata.
#
# Dependencies:
#   $(DOCS_STAMP) - Install the hash-verified documentation environment.
#
$(DOCS_SERVE_PYTHON): $(DOCS_STAMP)
	"$(DOCS_BIN)/zensical" serve

#
# $(OPEN): Open the production wiki in the default macOS browser.
#
# Dependencies:
#   $(BUILD_DEPENDS) - Look up the active host port through Docker Compose.
#
$(OPEN): $(BUILD_DEPENDS)
	@address="$$( $(DOCKER_COMPOSE) $(COMPOSE_PROJECT_OPTIONS) port "$(WIKI_SERVICE)" 8080 )" && open "http://localhost:$${address##*:}/wiki/"

#
# $(CLEAN_ARTIFACTS): Delete only files tracked by the site export manifest.
#
$(CLEAN_ARTIFACTS):
	python3 docker/publish-site.py --clean "$(SITE_OUTPUT_PATH)"

#
# $(DOCS_SERVE): Run the Compose authoring service with live reload.
#
# Dependencies:
#   $(BUILD_DEPENDS) - Ensure Docker and Docker Compose are installed.
#
$(DOCS_SERVE): $(BUILD_DEPENDS)
	@echo "\nStarting the authoring server on port $(DOCS_AUTHOR_PORT)."
	DOCS_AUTHOR_PORT=$(DOCS_AUTHOR_PORT) \
		$(DOCKER_COMPOSE) $(COMPOSE_AUTHOR_OPTIONS) run \
		$(COMPOSE_AUTHOR_RUN_OPTIONS) \
		$(AUTHORING_SERVICE)

#
# $(MARKDOWN): Lint every Markdown document with the repository rules.
#
$(MARKDOWN):
	@echo "\nLinting Markdown files."
	$(foreach exe,$(LINT_DEPENDENCIES), \
		$(if $(shell which $(exe) 2> /dev/null),,$(error "No $(exe) in PATH")))
	pre-commit run markdownlint-cli2 --all-files

#
# $(LINT): Run all repository lint and policy checks.
#
$(LINT):
	@echo "\nRunning repository validation hooks."
	$(foreach exe,$(LINT_DEPENDENCIES), \
		$(if $(shell which $(exe) 2> /dev/null),,$(error "No $(exe) in PATH")))
	pre-commit run --all-files

#
# $(CONFIG): Render and validate the Docker Compose application model.
#
# Dependencies:
#   $(BUILD_DEPENDS) - Ensure Docker and Docker Compose are installed.
#
$(CONFIG): $(BUILD_DEPENDS)
	$(DOCKER_COMPOSE) $(COMPOSE_PROJECT_OPTIONS) config $(COMPOSE_CONFIG_OPTIONS)

#
# $(ENV): Print the environment used to interpolate the Compose model.
#
# Dependencies:
#   $(BUILD_DEPENDS) - Ensure Docker and Docker Compose are installed.
#   $(CHECK_ENV) - Ensure the deployment environment file exists.
#
$(ENV): $(BUILD_DEPENDS) $(CHECK_ENV)
	$(DOCKER_COMPOSE) $(COMPOSE_PROJECT_OPTIONS) config $(COMPOSE_ENV_OPTIONS)

#
# $(PRINT_CONFIG): Print the raw uncommented Compose source.
#
$(PRINT_CONFIG):
	@awk '{ \
		sub(/#.*/, ""); \
		sub(/[[:space:]]+$$/, ""); \
		if (NF) print \
	}' $(COMPOSE_FILE)

#
# $(PRINT_ENV): Print the raw uncommented example environment configuration.
#
$(PRINT_ENV):
	@awk '{ \
		sub(/#.*/, ""); \
		sub(/[[:space:]]+$$/, ""); \
		if (NF) print \
	}' $(EXAMPLE_ENV_FILE)

#
# $(RUN): Start the published production image.
#
# Dependencies:
#   $(UP) - Pull and start the configured production image.
#
$(RUN): $(UP)

#
# $(UP): Pull and start the configured production image from GHCR.
#
# Dependencies:
#   $(BUILD_DEPENDS) - Ensure Docker and Docker Compose are installed.
#   $(CHECK_ENV) - Ensure the local environment file exists.
#
$(UP): $(BUILD_DEPENDS) $(CHECK_ENV)
	$(DOCKER_COMPOSE) $(COMPOSE_PROJECT_OPTIONS) pull "$(WIKI_SERVICE)"
	$(DOCKER_COMPOSE) $(COMPOSE_PROJECT_OPTIONS) up $(COMPOSE_UP_OPTIONS) "$(WIKI_SERVICE)"

#
# $(UP_BUILD): Start a separately tagged local source build.
#
# Dependencies:
#   $(BUILD) - Build the local runtime image with the overlay.
#
$(UP_BUILD): $(BUILD)
	$(DOCKER_COMPOSE) $(COMPOSE_PROJECT_OPTIONS) $(COMPOSE_BUILD_OPTIONS_FILE) up $(COMPOSE_UP_OPTIONS) "$(WIKI_SERVICE)"

#
# $(DOWN): Stop and remove the complete Compose stack.
#
# Dependencies:
#   $(BUILD_DEPENDS) - Ensure Docker and Docker Compose are installed.
#   $(CHECK_ENV) - Ensure the deployment environment file exists.
#
$(DOWN): $(BUILD_DEPENDS) $(CHECK_ENV)
	@echo "\nStopping the Celestial Codex Compose stack."
	$(DOCKER_COMPOSE) $(COMPOSE_PROJECT_OPTIONS) down \
		$(COMPOSE_DOWN_OPTIONS)

#
# $(LOGS): Follow output from the production service.
#
# Dependencies:
#   $(BUILD_DEPENDS) - Ensure Docker and Docker Compose are installed.
#   $(CHECK_ENV) - Ensure the deployment environment file exists.
#
$(LOGS): $(BUILD_DEPENDS) $(CHECK_ENV)
	@echo "\nShowing Celestial Codex logs."
	$(DOCKER_COMPOSE) $(COMPOSE_PROJECT_OPTIONS) logs \
		$(COMPOSE_LOGS_OPTIONS) \
		$(WIKI_SERVICE)

#
# $(HELP): Print help information.
#
$(HELP):
	@echo "Usage: make [TARGET]"
	@echo ""
	@echo "Targets:"
	$(call help_line,$(ALL),Displays the target index.)
	$(call help_line,$(BUILD),Builds a separately tagged local image through Compose.)
	$(call help_line,$(BUILD_DEPENDS),Ensures Docker and Compose are installed.)
	$(call help_line,$(BUILD_PLATFORMS),Check image builds for amd64/arm64/arm/v7.)
	$(call help_line,$(CHECK_ENV),Ensures .env exists.)
	$(call help_line,$(CLEAN_ARTIFACTS),Delete the generated static site; keep source files and Docker resources.)
	$(call help_line,$(CONFIG),Renders the Docker Compose model.)
	$(call help_line,$(DOWN),Stops and removes the complete Compose stack.)
	$(call help_line,$(ENV),Prints Compose interpolation values.)
	$(call help_line,$(LINT),Runs all pre-commit validation hooks.)
	$(call help_line,$(LOGS),Shows production service logs.)
	$(call help_line,$(MARKDOWN),Lints all Markdown documents.)
	$(call help_line,$(PRINT_CONFIG),Prints uncommented Compose YAML.)
	$(call help_line,$(PRINT_ENV),Prints uncommented example env values.)
	$(call help_line,$(RUN),Aliases the published-image startup.)
	$(call help_line,$(DOCS_SERVE),Preview documentation with live reload at localhost:8800.)
	$(call help_line,$(DOCS),Build documentation with strict checks and export it to site/.)
	$(call help_line,$(DOCS_PYTHON),Build the documentation and Git metadata with local Python.)
	$(call help_line,$(DOCS_SERVE_PYTHON),Preview the documentation with local Python.)
	$(call help_line,$(OPEN),Open the running production wiki on macOS.)
	$(call help_line,$(START),Alias for $(RUN).)
	$(call help_line,$(STOP),Alias for $(DOWN).)
	$(call help_line,$(UP),Pulls and starts the published GHCR image.)
	$(call help_line,$(UP_BUILD),Builds and starts the local source image.)
	$(call help_line,$(HELP),Displays this help message.)

#
# Compatibility aliases for established command names.
#
# Dependencies:
#   $(RUN) - Pull and start the published runtime.
#   $(DOWN) - Stop and remove the complete Compose stack.
#
$(START): $(RUN)
$(STOP): $(DOWN)
