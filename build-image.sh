#!/bin/bash

set -e

echo "🐳 Construyendo imagen Docker..."

cd source/webapp

# Construir imagen
docker build -t webapp:latest .

# Opcional: Tag para registry
# docker tag webapp:latest your-registry/webapp:latest
# docker push your-registry/webapp:latest

echo "✅ Imagen construida: webapp:latest"
