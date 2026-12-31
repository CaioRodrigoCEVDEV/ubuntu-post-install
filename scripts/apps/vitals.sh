#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/lib/common.sh"
common_init "Vitals"
common_ensure_dependencies

if ! command -v gnome-shell >/dev/null 2>&1 || ! command -v gnome-extensions >/dev/null 2>&1; then
    common_warn "GNOME Shell ou gnome-extensions não encontrado. Vitals foi ignorado neste ambiente."
    common_finish
    exit 0
fi
if gnome-extensions list 2>/dev/null | grep -qx 'Vitals@CoreCoding.com'; then
    common_log "Extensão Vitals já está instalada; pulando."
else
    shell_major="$(gnome-shell --version | grep -oE '[0-9]+' | head -n 1)"
    extension_json="$COMMON_TEMP_DIR/vitals-extension.json"
    zip_file="$COMMON_TEMP_DIR/vitals.zip"
    common_log "Buscando uma versão do Vitals compatível com GNOME Shell ${shell_major}..."
    curl -fsSL "https://extensions.gnome.org/extension-info/?pk=1460&shell_version=${shell_major}" -o "$extension_json"
    download_path="$(jq -r '.download_url // empty' "$extension_json")"
    [[ -n "$download_path" ]] || {
        common_error "O GNOME Extensions não informou um pacote compatível do Vitals."
        exit 1
    }
    if [[ "$download_path" == http* ]]; then
        curl -fL --retry 3 "$download_path" -o "$zip_file"
    else
        curl -fL --retry 3 "https://extensions.gnome.org${download_path}" -o "$zip_file"
    fi
    gnome-extensions install --force "$zip_file"
    common_success "Vitals instalado. A ativação fica para uma etapa posterior."
fi
common_finish
