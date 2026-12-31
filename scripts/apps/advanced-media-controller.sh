#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/lib/common.sh"
common_init "Advanced Media Controller"
common_ensure_dependencies
common_install_gnome_extension \
    "Advanced Media Controller" \
    "advanced-media-controller@sanjai.com" \
    "9184"
common_finish
