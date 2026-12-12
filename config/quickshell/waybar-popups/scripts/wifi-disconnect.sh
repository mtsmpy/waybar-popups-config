#!/usr/bin/env bash
set -euo pipefail

device="${1:-}"
profile="${2:-}"
if [[ -z "$device" ]]; then
    echo "No se encontró la interfaz Wi-Fi activa" >&2
    exit 2
fi
nmcli device disconnect "$device"
if [[ "$profile" == quickshell-wifi-* ]]; then
    nmcli connection delete id "$profile" >/dev/null 2>&1 || true
fi
