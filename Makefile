.PHONY: help build push
.DEFAULT_GOAL := help
SHELL := bash

# Colors Setting
RED=\033[0;31m
GREEN=\033[0;32m
YELLOW=\033[0;33m
NO_COLOR=\033[0m

# Default variables
CONTAINER_RUNTIME ?= podman
CONTAINER_FILE ?= Containerfile
CONTAINER_NAME ?= dev-toolbox
CONTAINER_VERSION ?= $(shell date +'%y.%U')
CONTAINER_REGISTRY ?= ghcr.io/elromanos

help: ## Display help information
	@echo -e "$(GREEN)Available targets:$(NO_COLOR)"
	@grep -h -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | grep -v ^help | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

build: ## Build the toolbx container
	@echo -e "$(GREEN)Building the container from $(YELLOW)$(CONTAINER_FILE)$(GREEN)...$(NO_COLOR)"
	@$(CONTAINER_RUNTIME) build --squash \
		--build-arg VERSION=$(CONTAINER_VERSION) \
		--tag localhost/$(CONTAINER_NAME):$(CONTAINER_VERSION) \
		--tag localhost/$(CONTAINER_NAME):latest \
		-f $(CONTAINER_FILE)

push: build ## Push the toolbx container to the registry
	@echo -e "$(GREEN)Pushing the container to the registry...$(NO_COLOR)"
	@$(CONTAINER_RUNTIME) push localhost/$(CONTAINER_NAME):$(CONTAINER_VERSION) $(CONTAINER_REGISTRY)/$(CONTAINER_NAME):$(CONTAINER_VERSION)
	@$(CONTAINER_RUNTIME) push localhost/$(CONTAINER_NAME):latest $(CONTAINER_REGISTRY)/$(CONTAINER_NAME):latest

