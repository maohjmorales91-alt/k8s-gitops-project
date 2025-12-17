.PHONY: help build setup status logs clean

help: ## Mostrar ayuda
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

build: ## Construir imagen Docker
	./build-image.sh

setup: ## Configurar FluxCD
	./setup-flux.sh

status: ## Ver estado del cluster
	@echo "=== FluxCD Status ==="
	flux get all
	@echo "\n=== Pods ==="
	kubectl get pods
	@echo "\n=== Services ==="
	kubectl get svc

logs: ## Ver logs de la aplicación
	kubectl logs -l app=webapp -f --tail=100

reconcile: ## Forzar reconciliación de FluxCD
	flux reconcile source git flux-system

clean: ## Limpiar recursos locales
	docker system prune -f
