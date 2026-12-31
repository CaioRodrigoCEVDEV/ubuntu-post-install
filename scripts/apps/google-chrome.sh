#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/lib/common.sh"
common_init "Google Chrome"
common_ensure_dependencies

if common_is_package_installed google-chrome-stable; then
    common_log "Google Chrome já está instalado; pulando."
else
    common_log "Configurando repositório oficial do Google Chrome..."
    common_add_apt_key 'https://dl.google.com/linux/linux_signing_key.pub' '/etc/apt/keyrings/google-chrome.gpg'
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main" \
        | sudo tee /etc/apt/sources.list.d/google-chrome.list >/dev/null
    sudo apt-get update
    common_apt_install google-chrome-stable
fi
common_finish
