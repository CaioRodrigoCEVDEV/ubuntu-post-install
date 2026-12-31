#!/usr/bin/env bash
#
# Ubuntu Post-Install
# Instalador principal: executa todos os instaladores individuais.
#
# Uso:
#   chmod +x instalar-ambiente.sh
#   ./instalar-ambiente.sh
#
# Para instalar apenas um aplicativo, consulte scripts/apps/.

set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$ROOT_DIR/lib/common.sh"
common_init "Instalador principal"

echo
echo "============================================================"
echo "                 UBUNTU POST-INSTALL"
echo "             Instalador modular de aplicativos"
echo "============================================================"
echo

common_log "Atualizando índices APT e instalando dependências básicas..."
sudo apt-get update
sudo apt-get install -y ca-certificates curl wget gnupg jq git apt-transport-https xz-utils

declare -a APP_SCRIPTS=(
    "vim.sh"
    "samba.sh"
    "google-chrome.sh"
    "virtualbox.sh"
    "dbeaver.sh"
    "docker.sh"
    "opencode.sh"
    "vlc.sh"
    "libreoffice.sh"
    "blesh.sh"
    "advanced-media-controller.sh"
    "gsconnect.sh"
    "vitals.sh"
)

declare -a INSTALLED=()
declare -a FAILED=()

for app in "${APP_SCRIPTS[@]}"; do
    app_path="$ROOT_DIR/scripts/apps/$app"
    app_name="${app%.sh}"

    echo
    echo "------------------------------------------------------------"
    common_log "Executando módulo: ${app_name}"
    echo "------------------------------------------------------------"

    if [[ ! -x "$app_path" ]]; then
        common_error "Módulo não encontrado ou sem permissão de execução: ${app_path}"
        FAILED+=("$app_name")
        continue
    fi

    if UBUNTU_POST_INSTALL_SKIP_DEPS=1 \
       UBUNTU_POST_INSTALL_SKIP_CONFIRM=1 \
       bash "$app_path"; then
        INSTALLED+=("$app_name")
    else
        common_warn "O módulo ${app_name} terminou com falha."
        FAILED+=("$app_name")
    fi
done

echo
echo "============================================================"
echo "                    RESUMO DA INSTALAÇÃO"
echo "============================================================"
echo
common_success "Módulos concluídos:"
if ((${#INSTALLED[@]})); then
    printf '  - %s\n' "${INSTALLED[@]}"
else
    echo "  Nenhum módulo concluído."
fi

echo
if ((${#FAILED[@]})); then
    common_warn "Módulos que apresentaram falha:"
    printf '  - %s\n' "${FAILED[@]}"
else
    common_success "Nenhuma falha registrada nos módulos."
fi

echo
common_log "Log principal: ${COMMON_LOG_FILE}"
echo "Observações:"
echo "  - Cada módulo também cria seu próprio arquivo de log."
echo "  - Para instalar um aplicativo isoladamente, execute o script correspondente em scripts/apps/."
echo "  - O instalador não configura compartilhamentos Samba nem projetos Docker."
echo "  - O usuário não é adicionado automaticamente ao grupo docker."
echo "  - As extensões GNOME são instaladas, mas não são ativadas automaticamente."
echo
common_success "Execução do instalador principal finalizada."
echo
