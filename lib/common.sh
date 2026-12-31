#!/usr/bin/env bash
# Funções compartilhadas pelos instaladores do Ubuntu Post-Install.

common_init() {
    local component="${1:-Componente}"
    if [[ ${EUID} -eq 0 ]]; then
        printf '[ERRO] Não execute este script como root. Execute com seu usuário normal.\n' >&2
        return 1
    fi

    if [[ ! -r /etc/os-release ]]; then
        printf '[ERRO] Não foi possível identificar a distribuição.\n' >&2
        return 1
    fi

    # shellcheck disable=SC1091
    source /etc/os-release
    if [[ "${ID:-}" != "ubuntu" ]]; then
        printf '[ERRO] Este instalador exige Ubuntu. Sistema detectado: %s\n' "${PRETTY_NAME:-desconhecido}" >&2
        return 1
    fi

    COMMON_ARCH="$(dpkg --print-architecture)"
    if [[ "$COMMON_ARCH" != "amd64" ]]; then
        printf '[ERRO] Arquitetura não suportada: %s (necessário amd64).\n' "$COMMON_ARCH" >&2
        return 1
    fi

    COMMON_VERSION="${VERSION_ID:-}"
    COMMON_CODENAME="${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}"
    case "$COMMON_VERSION" in
        24.04|25.10|26.04) ;;
        *)
            printf '[ERRO] Ubuntu %s não contemplado. Versões previstas: 24.04, 25.10 e 26.04.\n' "${COMMON_VERSION:-desconhecida}" >&2
            return 1
            ;;
    esac
    if [[ -z "$COMMON_CODENAME" ]]; then
        printf '[ERRO] Não foi possível identificar o codinome do Ubuntu.\n' >&2
        return 1
    fi

    COMMON_COMPONENT="$component"
    COMMON_TEMP_DIR="$(mktemp -d)"
    COMMON_LOG_FILE="${HOME}/ubuntu-post-install-${component//[^a-zA-Z0-9_-]/_}-$(date +%Y%m%d-%H%M%S).log"
    trap 'rm -rf "${COMMON_TEMP_DIR:-}"' EXIT

    COMMON_GREEN='\033[0;32m'
    COMMON_BLUE='\033[0;34m'
    COMMON_YELLOW='\033[1;33m'
    COMMON_RED='\033[0;31m'
    COMMON_NC='\033[0m'

    common_log "Sistema: ${PRETTY_NAME}"
    common_log "Componente: ${COMMON_COMPONENT}"
    common_log "Log: ${COMMON_LOG_FILE}"

    if [[ "$COMMON_VERSION" == "25.10" ]]; then
        common_warn "Ubuntu 25.10 está fora do suporte padrão desde julho de 2026."
        if [[ "${UBUNTU_POST_INSTALL_SKIP_CONFIRM:-0}" != "1" ]]; then
            local answer
            read -r -p "Deseja continuar mesmo assim? [s/N] " answer
            [[ "$answer" =~ ^[sS]$ ]] || {
                common_log "Operação cancelada pelo usuário."
                return 1
            }
        fi
    fi
}

common_log() {
    printf '%b[INFO]%b %s\n' "${COMMON_BLUE:-}" "${COMMON_NC:-}" "$*" | tee -a "${COMMON_LOG_FILE:-/dev/null}"
}

common_success() {
    printf '%b[ OK ]%b %s\n' "${COMMON_GREEN:-}" "${COMMON_NC:-}" "$*" | tee -a "${COMMON_LOG_FILE:-/dev/null}"
}

common_warn() {
    printf '%b[AVISO]%b %s\n' "${COMMON_YELLOW:-}" "${COMMON_NC:-}" "$*" | tee -a "${COMMON_LOG_FILE:-/dev/null}"
}

common_error() {
    printf '%b[ERRO]%b %s\n' "${COMMON_RED:-}" "${COMMON_NC:-}" "$*" | tee -a "${COMMON_LOG_FILE:-/dev/null}" >&2
}

common_is_package_installed() {
    dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q 'install ok installed'
}

common_ensure_dependencies() {
    if [[ "${UBUNTU_POST_INSTALL_SKIP_DEPS:-0}" == "1" ]]; then
        return 0
    fi
    common_log "Atualizando índices APT e instalando dependências..."
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl wget gnupg jq git apt-transport-https xz-utils
}

common_apt_install() {
    local package="$1"
    if common_is_package_installed "$package"; then
        common_log "$package já está instalado; pulando."
        return 0
    fi
    common_log "Instalando $package..."
    if sudo apt-get install -y "$package"; then
        common_success "$package instalado."
    else
        common_error "Falha ao instalar $package."
        return 1
    fi
}

common_add_apt_key() {
    local url="$1" destination="$2"
    sudo install -d -m 0755 /etc/apt/keyrings
    curl -fsSL "$url" | sudo gpg --dearmor --yes -o "$destination"
    sudo chmod a+r "$destination"
}

common_install_deb() {
    local label="$1" deb_path="$2"
    common_log "Instalando ${label}..."
    if sudo apt-get install -y "$deb_path"; then
        common_success "${label} instalado/atualizado."
    else
        common_error "Falha ao instalar ${label}."
        return 1
    fi
}

common_install_gnome_extension() {
    local label="$1" uuid="$2" pk="$3"

    if ! command -v gnome-shell >/dev/null 2>&1 || ! command -v gnome-extensions >/dev/null 2>&1; then
        common_warn "GNOME Shell ou gnome-extensions não encontrado. ${label} foi ignorado neste ambiente."
        return 0
    fi

    if gnome-extensions list 2>/dev/null | grep -qx "$uuid"; then
        common_log "Extensão ${label} já está instalada; pulando."
        return 0
    fi

    local shell_major extension_json zip_file download_path safe_name
    shell_major="$(gnome-shell --version | grep -oE '[0-9]+' | head -n 1)"
    safe_name="${uuid//[^a-zA-Z0-9_-]/_}"
    extension_json="$COMMON_TEMP_DIR/${safe_name}-extension.json"
    zip_file="$COMMON_TEMP_DIR/${safe_name}.zip"

    common_log "Buscando uma versão do ${label} compatível com GNOME Shell ${shell_major}..."
    curl -fsSL "https://extensions.gnome.org/extension-info/?pk=${pk}&shell_version=${shell_major}" -o "$extension_json"
    download_path="$(jq -r '.download_url // empty' "$extension_json")"
    [[ -n "$download_path" ]] || {
        common_error "O GNOME Extensions não informou um pacote compatível do ${label}."
        return 1
    }

    if [[ "$download_path" == http* ]]; then
        curl -fL --retry 3 "$download_path" -o "$zip_file"
    else
        curl -fL --retry 3 "https://extensions.gnome.org${download_path}" -o "$zip_file"
    fi

    gnome-extensions install --force "$zip_file"
    common_success "${label} instalado. A ativação fica para uma etapa posterior."
}

common_finish() {
    common_success "${COMMON_COMPONENT:-Instalação} finalizada."
    printf 'Log: %s\n' "${COMMON_LOG_FILE:-não disponível}"
}
