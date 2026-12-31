#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/lib/common.sh"
common_init "GSConnect"
common_ensure_dependencies
common_install_gnome_extension \
    "GSConnect" \
    "gsconnect@andyholmes.github.io" \
    "1319"
common_finish
