.DEFAULT_GOAL := help

ROOT_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
BACKEND_ENV_FILE ?= $(ROOT_DIR)/backend.env.local
FRONTEND_ENV_FILE ?= $(ROOT_DIR)/frontend.env.local
COMPOSE = set -a; . $(BACKEND_ENV_FILE); . $(FRONTEND_ENV_FILE); set +a; docker compose --project-directory $(ROOT_DIR) -f $(ROOT_DIR)/docker-compose.yml
LOCAL_COMPOSE = set -a; . $(BACKEND_ENV_FILE); . $(FRONTEND_ENV_FILE); set +a; docker compose --project-directory $(ROOT_DIR) -f $(ROOT_DIR)/docker-compose.yml -f $(ROOT_DIR)/docker-compose.local.yml

.PHONY: help init ensure-secret config build local-build local up-local start down restart ps status logs logs-backend shell migrate load-fixtures superuser backup-now

help: ## Show available commands
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z0-9_.-]+:.*##/ {printf "\033[36m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

init: ## Create local environment files from the templates if needed
	@test -f $(BACKEND_ENV_FILE) || cp $(ROOT_DIR)/backend.env $(BACKEND_ENV_FILE)
	@test -f $(FRONTEND_ENV_FILE) || cp $(ROOT_DIR)/frontend.env $(FRONTEND_ENV_FILE)
	@echo "Configuration is ready in $(BACKEND_ENV_FILE) and $(FRONTEND_ENV_FILE); set the secrets before starting."

ensure-secret: ## Generate DJANGO_SECRET_KEY when the template placeholder is still present
	@$(ROOT_DIR)/scripts/ensure-django-secret.sh $(BACKEND_ENV_FILE)

config: ensure-secret ## Validate the Docker Compose configuration
	@test -f $(BACKEND_ENV_FILE) || (echo "Missing file: $(BACKEND_ENV_FILE). Run 'make init'." >&2; exit 1)
	@test -f $(FRONTEND_ENV_FILE) || (echo "Missing file: $(FRONTEND_ENV_FILE). Run 'make init'." >&2; exit 1)
	$(COMPOSE) config --quiet

build: ## Clone the sources and build the CARE images
	@test -f $(BACKEND_ENV_FILE) || (echo "Missing file: $(BACKEND_ENV_FILE). Run 'make init'." >&2; exit 1)
	@test -f $(FRONTEND_ENV_FILE) || (echo "Missing file: $(FRONTEND_ENV_FILE). Run 'make init'." >&2; exit 1)
	BACKEND_ENV_FILE=$(BACKEND_ENV_FILE) FRONTEND_ENV_FILE=$(FRONTEND_ENV_FILE) $(ROOT_DIR)/scripts/build-images.sh

local-build: ## Build the CARE images for local HTTP testing at the configured local domain
	@test -f $(BACKEND_ENV_FILE) || (echo "Missing file: $(BACKEND_ENV_FILE). Run 'make init'." >&2; exit 1)
	@test -f $(FRONTEND_ENV_FILE) || (echo "Missing file: $(FRONTEND_ENV_FILE). Run 'make init'." >&2; exit 1)
	set -a; . $(BACKEND_ENV_FILE); . $(FRONTEND_ENV_FILE); set +a; CARE_SERVER_DOMAIN="$${CARE_LOCAL_DOMAIN:-care.local}" CARE_SERVER_PUBLIC_URL="$${CARE_LOCAL_PUBLIC_URL:-http://care.local}" BACKEND_ENV_FILE=$(BACKEND_ENV_FILE) FRONTEND_ENV_FILE=$(FRONTEND_ENV_FILE) $(ROOT_DIR)/scripts/build-images.sh

local: ensure-secret local-build ## Build and start the stack locally at the configured HTTP domain
	$(LOCAL_COMPOSE) up -d

up-local: local ## Alias for local

up: config ## Start or update the stack
	$(COMPOSE) up -d

start: up ## Alias for up

down: ## Stop and remove containers without removing volumes
	$(COMPOSE) down

restart: ## Restart the stack
	$(COMPOSE) restart

ps: ## Show the service status
	$(COMPOSE) ps

status: ps ## Alias for ps

logs: ## Follow logs from all services
	$(COMPOSE) logs -f --tail=100

logs-backend: ## Follow backend and worker logs
	$(COMPOSE) logs -f --tail=100 backend celery-worker celery-beat

shell: ## Open a shell in the backend
	$(COMPOSE) exec backend bash

migrate: ## Run Django migrations
	$(COMPOSE) exec backend python manage.py migrate

load-fixtures: ## Load CARE development fixtures
	$(COMPOSE) exec -e DJANGO_DEBUG=True -e DJANGO_ALLOWED_HOSTS='["testserver","localhost","127.0.0.1"]' backend python manage.py load_fixtures

superuser: ## Create a Django administrator account
	$(COMPOSE) exec backend python manage.py createsuperuser

backup-now: ## Restart the sidecar to trigger an immediate backup
	$(COMPOSE) restart backup
