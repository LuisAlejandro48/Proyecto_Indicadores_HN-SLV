#!/usr/bin/env bash
set -euo pipefail

repo='https://github.com/LuisAlejandro48/Proyecto_Indicadores_HN-SLV'
dest="${INDICADORES_DIR:-$HOME/Proyecto_Indicadores_HN-SLV}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if ! command -v curl >/dev/null; then
    echo 'Se requiere curl.' >&2; exit 1
fi

case "$(uname -s)" in
    Darwin)
        export PATH="$HOME/.docker/bin:/Applications/Docker.app/Contents/Resources/bin:$PATH"
        if ! command -v docker >/dev/null || ! docker compose version >/dev/null 2>&1; then
            if [ ! -d /Applications/Docker.app ]; then
                case "$(uname -m)" in
                    arm64) arch=arm64 ;;
                    x86_64) arch=amd64 ;;
                    *) echo 'Arquitectura no compatible.'; exit 1 ;;
                esac
                echo 'Descargando Docker Desktop...'
                curl -fL --retry 3 "https://desktop.docker.com/mac/main/$arch/Docker.dmg" -o "$tmp/Docker.dmg"
                mkdir "$tmp/mount"
                hdiutil attach "$tmp/Docker.dmg" -nobrowse -mountpoint "$tmp/mount"
                if ! sudo "$tmp/mount/Docker.app/Contents/MacOS/install"; then
                    hdiutil detach "$tmp/mount" || true
                    exit 1
                fi
                hdiutil detach "$tmp/mount"
            fi
        fi
        if ! docker info >/dev/null 2>&1; then
            open -a Docker
            echo 'Complete la configuracion de Docker Desktop si se solicita.'
        fi
        ;;
    Linux)
        if ! command -v docker >/dev/null; then
            echo 'Instalando Docker Engine...'
            curl -fsSL https://get.docker.com -o "$tmp/docker-install.sh"
            sudo sh "$tmp/docker-install.sh"
        fi
        if command -v systemctl >/dev/null && ! docker info >/dev/null 2>&1; then
            sudo systemctl start docker || true
        fi
        ;;
    *) echo 'En Windows utilice setup.ps1.'; exit 1 ;;
esac

# On Linux, use sudo for Docker if the current user has no socket access.
use_sudo=0
if [ "$(uname -s)" = Linux ] && ! docker info >/dev/null 2>&1; then
    if sudo docker info >/dev/null 2>&1; then use_sudo=1; fi
fi
if [ "$use_sudo" = 0 ]; then
    echo 'Comprobando Docker...'
    for ((i=0; i<90; i++)); do
        if docker info >/dev/null 2>&1; then break; fi
        sleep 2
    done
    docker info >/dev/null 2>&1 || { echo 'Docker no esta listo. Inicielo y ejecute el instalador nuevamente.'; exit 1; }
    docker compose version >/dev/null 2>&1 || { echo 'Falta Docker Compose v2. Instale o actualice el plugin Compose.'; exit 1; }
else
    sudo docker compose version >/dev/null 2>&1 || { echo 'Falta Docker Compose v2.'; exit 1; }
fi

if [ ! -e "$dest" ]; then
    echo 'Descargando proyecto...'
    curl -fL --retry 3 "$repo/archive/refs/heads/main.tar.gz" -o "$tmp/project.tar.gz"
    mkdir -p "$(dirname "$dest")"
    mkdir "$tmp/project"
    tar -xzf "$tmp/project.tar.gz" -C "$tmp/project" --strip-components=1
    mv "$tmp/project" "$dest"
fi
if [ ! -f "$dest/install.sh" ] || [ ! -f "$dest/docker-compose.yml" ]; then
    echo "La carpeta $dest ya existe y no contiene el proyecto esperado."; exit 1
fi
cd "$dest"
if [ "$use_sudo" = 1 ]; then
    sudo bash install.sh
else
    bash install.sh
fi

# Instalador para Linux y macOS
