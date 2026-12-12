#!/usr/bin/env bash
set -euo pipefail

profile="${1:-}"
if [[ -z "$profile" ]]; then
    echo "Falta el perfil guardado" >&2
    exit 2
fi
exec nmcli --wait 35 connection up id "$profile"
