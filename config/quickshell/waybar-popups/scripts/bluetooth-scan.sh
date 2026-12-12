#!/usr/bin/env bash
set -euo pipefail

run_bt() {
    local output
    if ! output="$(bluetoothctl "$@" 2>&1)"; then
        printf '%s\n' "$output" >&2
        return 1
    fi
    if grep -Eqi 'failed|no default controller|not available|not ready' <<<"$output"; then
        printf '%s\n' "$output" >&2
        return 1
    fi
    printf '%s\n' "$output"
}

case "${1:-}" in
    on)
        run_bt scan on
        ;;
    refresh)
        run_bt scan off >/dev/null 2>&1 || true
        sleep 1
        run_bt scan on
        ;;
    off)
        run_bt scan off >/dev/null 2>&1 || true
        ;;
    *)
        echo "Uso: bluetooth-scan.sh on|refresh|off" >&2
        exit 2
        ;;
esac
