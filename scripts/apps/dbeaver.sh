#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/lib/common.sh"
common_init "DBeaver"
common_ensure_dependencies

if common_is_package_installed dbeaver-ce; then
    common_log "DBeaver Community já está instalado; pulando."
else
    common_log "Configurando repositório oficial DBeaver..."
    common_add_apt_key 'https://dbeaver.io/debs/dbeaver.gpg.key' '/etc/apt/keyrings/dbeaver.gpg'
    echo "deb [signed-by=/etc/apt/keyrings/dbeaver.gpg] https://dbeaver.io/debs/dbeaver-ce /" \
        | sudo tee /etc/apt/sources.list.d/dbeaver.list >/dev/null
    sudo apt-get update
    common_apt_install dbeaver-ce
fi
common_finish
