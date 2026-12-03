#!/usr/bin/env bash

set -e

cd "$(dirname "$0")"

echo "Instalando proyecto Indicadores HN-SLV..."

if ! command -v docker >/dev/null 2>&1; then
    echo "Error: Docker no esta instalado."
    exit 1
fi

if ! docker info >/dev/null 2>&1; then
    echo "Error: Inicie Docker antes de continuar."
    exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
    echo "Error: Docker Compose no esta disponible."
    exit 1
fi

echo "Validando configuracion..."
docker compose config --quiet

echo "Descargando imagen..."
docker compose pull

echo "Iniciando Grafana..."
docker compose up -d

echo "Comprobando servicio..."

for i in $(seq 1 90); do
    if curl -fsS http://localhost:3000/api/health >/dev/null 2>&1; then
        echo ""
        echo "Instalacion completada."
        echo "URL: http://localhost:3000"
        echo "Usuario inicial: admin"
        echo "Contrasena inicial: admin"
        exit 0
    fi
    sleep 2
done

echo "Error: Grafana no responde."
docker compose logs --tail 50
exit 1

# Instalacion local del proyecto
