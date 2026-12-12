#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
    on|off)
        exec nmcli radio wifi "$1"
        ;;
    *)
        echo "Uso: wifi-radio.sh on|off" >&2
        exit 2
        ;;
esac
