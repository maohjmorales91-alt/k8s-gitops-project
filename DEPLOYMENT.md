# Guía de Despliegue GitOps

## Prerrequisitos

### 1. Instalar herramientas
```bash
# Flux CLI
curl -s https://fluxcd.io/install.sh | sudo bash

# kubectl (si no está instalado)
brew install kubectl

# Docker
brew install docker
```

### 2. Cluster Kubernetes
- Tener un cluster K8s funcionando
- kubectl configurado para acceder al cluster

## Despliegue

### 1. Fork y clonar repositorio
```bash
# Fork este repo en GitHub
# Luego clonar tu fork
git clone https://github.com/TU-USUARIO/k8s-gitops-project
cd k8s-gitops-project
```

### 2. Construir imagen Docker
```bash
./build-image.sh
```

### 3. Configurar FluxCD
```bash
./setup-flux.sh
```

### 4. Verificar despliegue
```bash
# Ver estado de FluxCD
flux get all

# Ver pods
kubectl get pods

# Ver servicios
kubectl get svc

# Ver ingress
kubectl get ingress
```

## Características Implementadas

### ✅ ConfigMaps
- `webapp-config`: Configuración de la aplicación
- `postgres-config`: Configuración de PostgreSQL

### ✅ Alta Disponibilidad
- 3 réplicas mínimas de la webapp
- HorizontalPodAutoscaler configurado
- Rolling updates sin downtime

### ✅ Servicios
- `webapp-service`: Expone la aplicación web
- `postgres-service`: Expone la base de datos

### ✅ Pods Inmutables
- Usuario no-root (UID 1001)
- Read-only root filesystem
- Capabilities dropped
- Security contexts estrictos

### ✅ Mejores Prácticas de Seguridad
- No privilegios elevados
- Recursos limitados
- Health checks configurados
- Secrets para credenciales

### ✅ GitOps con FluxCD
- Sincronización automática desde Git
- Reconciliación cada 5-10 minutos
- Dependencias entre componentes

## Arquitectura

```
┌─────────────────┐    ┌─────────────────┐
│   Ingress       │    │   FluxCD        │
│   (External)    │    │   (GitOps)      │
└─────────────────┘    └─────────────────┘
         │                       │
         ▼                       ▼
┌─────────────────┐    ┌─────────────────┐
│   WebApp        │    │   Git Repo      │
│   (3 replicas)  │◄───┤   (Source)      │
└─────────────────┘    └─────────────────┘
         │
         ▼
┌─────────────────┐
│   PostgreSQL    │
│   (StatefulSet) │
└─────────────────┘
```

## Comandos Útiles

### FluxCD
```bash
# Ver estado general
flux get all

# Ver logs
flux logs

# Forzar reconciliación
flux reconcile source git flux-system

# Suspender/reanudar
flux suspend kustomization apps
flux resume kustomization apps
```

### Kubernetes
```bash
# Ver pods con detalles
kubectl get pods -o wide

# Ver logs de la aplicación
kubectl logs -l app=webapp -f

# Describir pod
kubectl describe pod <pod-name>

# Ejecutar comando en pod
kubectl exec -it <pod-name> -- /bin/sh

# Ver eventos
kubectl get events --sort-by=.metadata.creationTimestamp
```

### Troubleshooting
```bash
# Verificar configuración de FluxCD
flux check

# Ver estado de reconciliación
flux get kustomizations

# Ver fuentes Git
flux get sources git

# Logs de controladores
kubectl logs -n flux-system -l app=kustomize-controller
kubectl logs -n flux-system -l app=source-controller
```

## Actualización de la Aplicación

1. **Modificar código** en `source/webapp/`
2. **Construir nueva imagen**: `./build-image.sh`
3. **Actualizar deployment** en `apps/webapp/deployment.yaml`
4. **Commit y push** a GitHub
5. **FluxCD sincroniza automáticamente** (o forzar con `flux reconcile`)

## Seguridad

### Pods Inmutables
- Filesystem de solo lectura
- Usuario no-root
- Sin capabilities privilegiadas
- Volumes temporales para escritura

### Secrets Management
- Credenciales en Secrets de K8s
- No hardcodeadas en código
- Base64 encoded (cambiar por herramientas como Sealed Secrets en producción)

### Network Policies (Opcional)
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: webapp-netpol
spec:
  podSelector:
    matchLabels:
      app: webapp
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: ingress-nginx
  egress:
  - to:
    - podSelector:
        matchLabels:
          app: postgres
```
