#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/lib/common.sh"
common_init "OpenCode Desktop"
common_ensure_dependencies

if common_is_package_installed opencode-desktop; then
    common_log "OpenCode Desktop já está instalado; pulando."
else
    local_api="$COMMON_TEMP_DIR/opencode-release.json"
    deb="$COMMON_TEMP_DIR/opencode-desktop.deb"
    common_log "Consultando a última versão do OpenCode Desktop no GitHub..."
    curl -fsSL \
        -H 'Accept: application/vnd.github+json' \
        -H 'X-GitHub-Api-Version: 2022-11-28' \
        'https://api.github.com/repos/anomalyco/opencode/releases/latest' \
        -o "$local_api"

    asset_url="$(jq -r '.assets[]? | select(.name == "opencode-desktop-linux-amd64.deb") | .browser_download_url' "$local_api" | head -n 1)"
    asset_digest="$(jq -r '.assets[]? | select(.name == "opencode-desktop-linux-amd64.deb") | (.digest // empty)' "$local_api" | head -n 1)"
    if [[ -z "$asset_url" || "$asset_url" == "null" ]]; then
        common_error "O release mais recente não publicou o pacote .deb amd64 esperado."
        exit 1
    fi
    curl -fL --retry 3 --retry-delay 2 "$asset_url" -o "$deb"
    if [[ "$asset_digest" == sha256:* ]]; then
        expected="${asset_digest#sha256:}"
        actual="$(sha256sum "$deb" | awk '{print $1}')"
        [[ "$actual" == "$expected" ]] || {
            common_error "Checksum SHA-256 do OpenCode não confere."
            exit 1
        }
        common_success "Checksum do OpenCode validado."
    else
        common_warn "GitHub não forneceu checksum SHA-256; seguindo com a instalação via HTTPS."
    fi
    common_install_deb "OpenCode Desktop" "$deb"
fi
common_finish
