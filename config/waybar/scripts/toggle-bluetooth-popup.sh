#!/usr/bin/env bash
set -euo pipefail

cursor="$(hyprctl cursorpos -j)"
read -r cursor_x cursor_y < <(jq -r '.x, .y' <<<"$cursor" | xargs)
monitor="$(hyprctl monitors -j | jq -c --argjson x "$cursor_x" --argjson y "$cursor_y" \
    '[.[] | select($x >= .x and $x < (.x + .width) and $y >= .y and $y < (.y + .height))][0] // .[0]')"
monitor_x="$(jq -r '.x' <<<"$monitor")"
monitor_y="$(jq -r '.y' <<<"$monitor")"

local_x=$((cursor_x - monitor_x))
local_y=$((cursor_y - monitor_y))

exec qs ipc --path "$HOME/.config/quickshell" call waybarBluetooth toggleAt "$local_x" "$local_y"
