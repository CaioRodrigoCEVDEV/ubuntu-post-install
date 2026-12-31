#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/lib/common.sh"
common_init "Vitals"
common_ensure_dependencies
common_install_gnome_extension "Vitals" "Vitals@CoreCoding.com" "1460"
common_finish
