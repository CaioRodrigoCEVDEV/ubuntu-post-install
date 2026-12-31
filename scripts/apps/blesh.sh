#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/lib/common.sh"
common_init "ble.sh"
common_ensure_dependencies

install_dir="${HOME}/.local/share"
ble_file="${install_dir}/blesh/ble.sh"
bashrc="${HOME}/.bashrc"
marker="# >>> ble.sh (Bash Line Editor) >>>"

if [[ -f "$ble_file" ]]; then
    common_log "ble.sh já está instalado em ${ble_file}; pulando download."
else
    archive="$COMMON_TEMP_DIR/ble-nightly.tar.xz"
    archive_dir="$COMMON_TEMP_DIR/ble-nightly"
    common_log "Baixando a versão nightly oficial do ble.sh..."
    curl -fL --retry 3 --retry-delay 2 \
        'https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz' \
        -o "$archive"
    tar -xJf "$archive" -C "$COMMON_TEMP_DIR"
    [[ -f "${archive_dir}/ble.sh" ]] || {
        common_error "O pacote baixado não contém ble-nightly/ble.sh."
        exit 1
    }
    mkdir -p "$install_dir"
    bash "${archive_dir}/ble.sh" --install "$install_dir"
    [[ -f "$ble_file" ]] || {
        common_error "O arquivo ble.sh não foi encontrado após a instalação."
        exit 1
    }
    common_success "ble.sh instalado em ${ble_file}."
fi

touch "$bashrc"
if ! grep -Fq "$marker" "$bashrc"; then
    cat >> "$bashrc" <<'BLESH_BASHRC'

# >>> ble.sh (Bash Line Editor) >>>
if [[ $- == *i* && -r "$HOME/.local/share/blesh/ble.sh" ]]; then
    source -- "$HOME/.local/share/blesh/ble.sh"
fi
# <<< ble.sh (Bash Line Editor) <<<
BLESH_BASHRC
    common_success "Inicialização automática configurada no ~/.bashrc."
else
    common_log "Configuração do ble.sh já existe no ~/.bashrc; nenhuma duplicação foi feita."
fi
common_finish
