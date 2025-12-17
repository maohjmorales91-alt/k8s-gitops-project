#!/bin/bash

set -e

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}🚀 Configurando FluxCD GitOps${NC}"

# Verificar dependencias
check_dependencies() {
    echo -e "${YELLOW}Verificando dependencias...${NC}"
    
    command -v kubectl >/dev/null 2>&1 || { echo -e "${RED}kubectl no está instalado${NC}"; exit 1; }
    command -v flux >/dev/null 2>&1 || { echo -e "${RED}flux CLI no está instalado${NC}"; exit 1; }
    
    echo -e "${GREEN}✓ Dependencias verificadas${NC}"
}

# Instalar FluxCD
install_flux() {
    echo -e "${YELLOW}Instalando FluxCD...${NC}"
    
    # Verificar si ya está instalado
    if kubectl get namespace flux-system >/dev/null 2>&1; then
        echo -e "${YELLOW}FluxCD ya está instalado${NC}"
        return
    fi
    
    # Pre-check
    flux check --pre
    
    # Bootstrap FluxCD
    read -p "GitHub username: " GITHUB_USER
    read -p "GitHub repository name (k8s-gitops-project): " GITHUB_REPO
    GITHUB_REPO=${GITHUB_REPO:-k8s-gitops-project}
    
    flux bootstrap github \
        --owner=$GITHUB_USER \
        --repository=$GITHUB_REPO \
        --branch=main \
        --path=./clusters/production \
        --personal
    
    echo -e "${GREEN}✓ FluxCD instalado y configurado${NC}"
}

# Verificar estado
check_status() {
    echo -e "${YELLOW}Verificando estado de FluxCD...${NC}"
    
    # Esperar a que FluxCD esté listo
    kubectl wait --for=condition=ready pod -l app=source-controller -n flux-system --timeout=300s
    kubectl wait --for=condition=ready pod -l app=kustomize-controller -n flux-system --timeout=300s
    
    # Mostrar estado
    flux get sources git
    flux get kustomizations
    
    echo -e "${GREEN}✓ FluxCD está funcionando correctamente${NC}"
}

# Función principal
main() {
    check_dependencies
    install_flux
    check_status
    
    echo -e "${GREEN}"
    echo "🎉 Setup completado!"
    echo ""
    echo "Comandos útiles:"
    echo "- Ver estado: flux get all"
    echo "- Ver logs: flux logs"
    echo "- Reconciliar: flux reconcile source git flux-system"
    echo "- Ver aplicaciones: kubectl get pods"
    echo -e "${NC}"
}

main "$@"
