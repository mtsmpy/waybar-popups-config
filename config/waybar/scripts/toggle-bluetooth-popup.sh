#!/usr/bin/env bash
set -euo pipefail

command -v qs >/dev/null || { echo "Quickshell (qs) no está instalado" >&2; exit 1; }
command -v hyprctl >/dev/null || { echo "Este menú emergente requiere Hyprland" >&2; exit 1; }

cursor="$(hyprctl cursorpos -j)"
read -r cursor_x cursor_y < <(jq -r '.x, .y' <<<"$cursor" | xargs)
monitor="$(hyprctl monitors -j | jq -c --argjson x "$cursor_x" --argjson y "$cursor_y" \
    '[.[] | select($x >= .x and $x < (.x + .width) and $y >= .y and $y < (.y + .height))][0] // .[0]')"
monitor_x="$(jq -r '.x' <<<"$monitor")"
monitor_y="$(jq -r '.y' <<<"$monitor")"
output="$(jq -r '.name' <<<"$monitor")"
local_x=$((cursor_x - monitor_x))
local_y=$((cursor_y - monitor_y))
qs_config="$HOME/.config/quickshell/waybar-popups/shell.qml"

qs --no-duplicate --daemonize --path "$qs_config"
for _ in {1..30}; do
    if qs ipc --path "$qs_config" call waybarBluetooth toggleAt "$local_x" "$local_y" "$output" >/dev/null 2>&1; then
        exit 0
    fi
    sleep 0.1
done

echo "No se pudo abrir el menú emergente de Waybar" >&2
exit 1
