#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/lib/common.sh"
common_init "VirtualBox"
common_ensure_dependencies

if common_is_package_installed virtualbox-7.2; then
    common_log "VirtualBox 7.2 já está instalado; pulando."
else
    common_log "Configurando repositório oficial Oracle VirtualBox..."
    common_add_apt_key 'https://www.virtualbox.org/download/oracle_vbox_2016.asc' '/etc/apt/keyrings/oracle-virtualbox.gpg'
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/oracle-virtualbox.gpg] https://download.virtualbox.org/virtualbox/debian ${COMMON_CODENAME} contrib" \
        | sudo tee /etc/apt/sources.list.d/virtualbox.list >/dev/null
    sudo apt-get update
    common_apt_install virtualbox-7.2
fi
common_finish
