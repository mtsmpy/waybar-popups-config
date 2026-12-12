#!/usr/bin/env bash
set -euo pipefail

action="${1:-}"
address="${2:-}"
if [[ ! "$address" =~ ^([[:xdigit:]]{2}:){5}[[:xdigit:]]{2}$ ]]; then
    echo "Uso: bluetooth-pair-connect.sh connect|disconnect AA:BB:CC:DD:EE:FF" >&2
    exit 2
fi

run_bt() {
    local output
    if ! output="$(bluetoothctl "$@" 2>&1)"; then
        printf '%s\n' "$output" >&2
        return 1
    fi
    if grep -Eqi 'failed|not available|not connected|not paired|authentication canceled|no default controller' <<<"$output"; then
        printf '%s\n' "$output" >&2
        return 1
    fi
    printf '%s\n' "$output"
}

case "$action" in
    connect)
        if ! bluetoothctl info "$address" 2>/dev/null | grep -q 'Paired: yes'; then
            run_bt --agent NoInputNoOutput --timeout 35 pair "$address"
            run_bt trust "$address"
        fi
        run_bt --timeout 25 connect "$address"
        ;;
    disconnect)
        run_bt disconnect "$address"
        ;;
    *)
        echo "Uso: bluetooth-pair-connect.sh connect|disconnect AA:BB:CC:DD:EE:FF" >&2
        exit 2
        ;;
esac
