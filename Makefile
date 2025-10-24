.PHONY: help build up down logs clean attack-menu detect monitor

# Colors for output
RED := \033[0;31m
GREEN := \033[0;32m
YELLOW := \033[1;33m
BLUE := \033[0;34m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "$(BLUE)═══════════════════════════════════════════════════════════$(NC)"
	@echo "$(BLUE)║           BACKDOOR DEMO - MAKE COMMANDS                   ║$(NC)"
	@echo "$(BLUE)═══════════════════════════════════════════════════════════$(NC)"
	@echo ""
	@echo "$(GREEN)Available commands:$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-15s$(NC) %s\n", $$1, $$2}'
	@echo ""

build: ## Build all Docker containers
	@echo "$(GREEN)[*] Building Docker containers...$(NC)"
	docker-compose build

up: ## Start all containers
	@echo "$(GREEN)[*] Starting backdoor demo environment...$(NC)"
	docker-compose up -d
	@echo ""
	@echo "$(GREEN)✓ Demo environment started!$(NC)"
	@echo ""
	@echo "$(YELLOW)Access points:$(NC)"
	@echo "  • Victim Web App:     $(BLUE)http://localhost:8080$(NC)"
	@echo "  • Monitoring Dashboard: $(BLUE)http://localhost:9090$(NC)"
	@echo ""
	@echo "$(YELLOW)To access attacker console:$(NC)"
	@echo "  $(BLUE)make attack-menu$(NC)"
	@echo ""

down: ## Stop all containers
	@echo "$(RED)[*] Stopping backdoor demo environment...$(NC)"
	docker-compose down

restart: down up ## Restart all containers

logs: ## View logs from all containers
	docker-compose logs -f

logs-victim: ## View victim container logs
	docker-compose logs -f victim-app

logs-attacker: ## View attacker container logs
	docker-compose logs -f attacker-tools

logs-monitor: ## View monitoring container logs
	docker-compose logs -f monitoring

status: ## Show status of all containers
	@echo "$(GREEN)[*] Container status:$(NC)"
	@docker-compose ps

attack-menu: ## Access attacker console with interactive menu
	@echo "$(GREEN)[*] Opening attacker console...$(NC)"
	docker exec -it backdoor-attacker /attacks/menu.sh

attack-shell: ## Access attacker bash shell
	docker exec -it backdoor-attacker /bin/bash

victim-shell: ## Access victim bash shell
	docker exec -it backdoor-victim /bin/bash

detect: ## Run detection scripts on victim
	@echo "$(YELLOW)[*] Running detection scripts...$(NC)"
	@echo ""
	@echo "$(GREEN)[1] Web Shell Detection$(NC)"
	docker exec backdoor-victim /bin/bash -c "cd /var/www/html && bash -c '$$(cat detection/scan_webshell.sh)' /var/www/html"
	@echo ""
	@echo "$(GREEN)[2] Network Analysis$(NC)"
	docker exec backdoor-victim /bin/bash detection/network_analysis.sh || true
	@echo ""
	@echo "$(GREEN)[3] Persistence Check$(NC)"
	docker exec backdoor-victim /bin/bash detection/persistence_scan.sh || true

monitor: ## Open monitoring dashboard in browser
	@echo "$(GREEN)[*] Opening monitoring dashboard...$(NC)"
	@open http://localhost:9090 2>/dev/null || xdg-open http://localhost:9090 2>/dev/null || echo "Open http://localhost:9090 in your browser"

clean: ## Remove all containers, volumes, and images
	@echo "$(RED)[*] Cleaning up demo environment...$(NC)"
	docker-compose down -v --rmi all
	@echo "$(GREEN)✓ Cleanup complete$(NC)"

demo: ## Run full demo workflow
	@echo "$(BLUE)═══════════════════════════════════════════════════════════$(NC)"
	@echo "$(BLUE)║              BACKDOOR DEMO WORKFLOW                       ║$(NC)"
	@echo "$(BLUE)═══════════════════════════════════════════════════════════$(NC)"
	@echo ""
	@echo "$(YELLOW)Starting demo environment...$(NC)"
	@make up
	@sleep 5
	@echo ""
	@echo "$(YELLOW)Demo environment is ready!$(NC)"
	@echo ""
	@echo "$(GREEN)Next steps:$(NC)"
	@echo "  1. View vulnerable web app: $(BLUE)http://localhost:8080$(NC)"
	@echo "  2. View monitoring dashboard: $(BLUE)http://localhost:9090$(NC)"
	@echo "  3. Run attacks: $(BLUE)make attack-menu$(NC)"
	@echo "  4. Run detection: $(BLUE)make detect$(NC)"
	@echo ""

install-deps: ## Install required dependencies (run once)
	@echo "$(GREEN)[*] Checking dependencies...$(NC)"
	@command -v docker >/dev/null 2>&1 || { echo "$(RED)Docker is not installed. Please install Docker first.$(NC)"; exit 1; }
	@command -v docker-compose >/dev/null 2>&1 || { echo "$(RED)Docker Compose is not installed. Please install Docker Compose first.$(NC)"; exit 1; }
	@echo "$(GREEN)✓ All dependencies are installed$(NC)"

.DEFAULT_GOAL := help

