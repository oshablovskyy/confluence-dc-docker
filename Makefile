.PHONY: help start stop restart status stats logs logs-confluence logs-db clean reset shell db-shell url version

COMPOSE := docker compose

help: ## Show this help message
	@echo "Confluence Data Center - Local Development Instance"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Lifecycle:"
	@echo "  start            Start Confluence and PostgreSQL containers"
	@echo "  stop             Stop all containers (data preserved)"
	@echo "  restart          Restart all containers"
	@echo "  status           Show container status and health"
	@echo "  stats            Show container resource usage (CPU, memory, I/O)"
	@echo ""
	@echo "Logs:"
	@echo "  logs             Follow logs for all containers"
	@echo "  logs-confluence  Follow Confluence container logs"
	@echo "  logs-db          Follow PostgreSQL container logs"
	@echo ""
	@echo "Maintenance:"
	@echo "  clean            Stop and remove containers (data preserved in volumes)"
	@echo "  reset            Stop containers and delete all data volumes (DESTRUCTIVE)"
	@echo "  shell            Open bash shell in Confluence container"
	@echo "  db-shell         Open psql shell in PostgreSQL container"
	@echo ""
	@echo "Info:"
	@echo "  url              Print the Confluence URL"
	@echo "  version          Show Confluence image version"
	@echo ""
	@echo "Configuration:"
	@echo "  Copy .env.example to .env to customize settings"
	@echo "  Default URL: http://localhost:8090"

start: ## Start Confluence and PostgreSQL containers
	$(COMPOSE) up -d
	@echo ""
	@echo "Confluence is starting up..."
	@echo "Usually this may take up to 5 minutes or 7-10 minutes or more on first launch."
	@echo "Do not hesitate to explore the logs with 'make logs' or 'make logs-confluence' to see the progress and know when it's ready."
	@echo "Access Confluence at: http://localhost:$${CONFLUENCE_PORT:-8090}"

stop: ## Stop all containers (data preserved)
	$(COMPOSE) stop

restart: ## Restart all containers
	$(COMPOSE) restart

status: ## Show container status and health
	$(COMPOSE) ps

stats: ## Show container resource usage (CPU, memory, I/O)
	docker stats --no-stream confluence confluence-db

logs: ## Follow logs for all containers
	$(COMPOSE) logs -f

logs-confluence: ## Follow Confluence container logs
	$(COMPOSE) logs -f confluence

logs-db: ## Follow PostgreSQL container logs
	$(COMPOSE) logs -f postgres

clean: ## Stop and remove containers (data preserved in volumes)
	$(COMPOSE) down

reset: ## Stop containers and delete all data volumes (DESTRUCTIVE)
	@echo "WARNING: This will delete all Confluence data and database contents!"
	@read -p "Are you sure? [y/N] " confirm && [ "$$confirm" = "y" ] || exit 1
	$(COMPOSE) down -v

shell: ## Open bash shell in Confluence container
	docker exec -it confluence bash

db-shell: ## Open psql shell in PostgreSQL container
	docker exec -it confluence-db psql -U $${POSTGRES_USER:-confluence} -d $${POSTGRES_DB:-confluence}

url: ## Print the Confluence URL
	@echo "http://localhost:$${CONFLUENCE_PORT:-8090}"

version: ## Show Confluence image version
	@docker inspect --format '{{.Config.Image}}' confluence 2>/dev/null || echo "Container not running"
