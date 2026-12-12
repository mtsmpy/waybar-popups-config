#!/usr/bin/env bash
set -euo pipefail

ssid="${1:-}"
security="${2:-}"
bssid="${3:-}"
if [[ -z "$ssid" ]]; then
    echo "Falta el nombre de la red Wi-Fi" >&2
    exit 2
fi

# La clave llega por stdin para que no aparezca en los argumentos del proceso.
password=""
IFS= read -r password || true
profile="quickshell-wifi-$$"

if [[ -n "$security" && "$security" != "--" && -z "$password" ]]; then
    echo "La red requiere una contraseña" >&2
    exit 2
fi

args=(connection add save no type wifi con-name "$profile" ssid "$ssid" autoconnect no)
if [[ -n "$bssid" ]]; then
    args+=(wifi.bssid "$bssid")
fi
if [[ -n "$security" && "$security" != "--" ]]; then
    if [[ "$security" == *WEP* ]]; then
        args+=(wifi-sec.key-mgmt none wifi-sec.wep-key0 "$password")
    else
        key_mgmt="wpa-psk"
        if [[ "$security" == *WPA3* && "$security" != *WPA2* ]]; then
            key_mgmt="sae"
        fi
        args+=(wifi-sec.key-mgmt "$key_mgmt" wifi-sec.psk "$password")
    fi
fi

if ! nmcli "${args[@]}"; then
    exit 1
fi

if ! nmcli --wait 35 connection up id "$profile"; then
    nmcli connection delete id "$profile" >/dev/null 2>&1 || true
    exit 1
fi
