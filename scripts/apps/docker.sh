#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/lib/common.sh"
common_init "Docker"
common_ensure_dependencies

if [[ "$COMMON_VERSION" == "25.10" ]]; then
    common_warn "Usando os pacotes Docker mantidos pelo Ubuntu como alternativa para 25.10."
    if common_is_package_installed docker.io; then
        common_log "docker.io já está instalado; pulando."
    else
        sudo apt-get install -y docker.io docker-compose-v2
    fi
else
    if common_is_package_installed docker-ce; then
        common_log "Docker Engine já está instalado; pulando."
    else
        common_log "Configurando repositório oficial Docker..."
        sudo install -m 0755 -d /etc/apt/keyrings
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o "$COMMON_TEMP_DIR/docker.asc"
        sudo install -m 0644 "$COMMON_TEMP_DIR/docker.asc" /etc/apt/keyrings/docker.asc
        cat <<EOF | sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${COMMON_CODENAME}
Components: stable
Architectures: amd64
Signed-By: /etc/apt/keyrings/docker.asc
EOF
        sudo apt-get update
        sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    fi
fi
common_finish
