# Kubernetes GitOps Project with FluxCD

Aplicación web con base de datos desplegada usando GitOps con FluxCD.

## Características

- ✅ App web (Node.js) con base de datos (PostgreSQL)
- ✅ ConfigMaps para configuración
- ✅ Alta disponibilidad (múltiples réplicas)
- ✅ Servicios para exposición
- ✅ Pods inmutables (no root, read-only filesystem)
- ✅ GitOps con FluxCD
- ✅ Mejores prácticas de seguridad

## Estructura

```
├── clusters/           # Configuración de FluxCD
├── apps/              # Manifiestos de aplicaciones
├── infrastructure/    # Componentes base (ingress, monitoring)
└── source/           # Código fuente de la aplicación
```

## Despliegue

1. Fork este repositorio
2. Configurar FluxCD: `./setup-flux.sh`
3. FluxCD sincroniza automáticamente los cambios
