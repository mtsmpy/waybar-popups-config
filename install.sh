#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"

if [[ ! -f "$ROOT/config/waybar/config" ]]; then
    echo "No encuentro config/waybar/config. Ejecuta este script desde una copia completa del proyecto." >&2
    exit 1
fi
if [[ ! -x "$(command -v pacman || true)" ]]; then
    echo "Este instalador está pensado para Arch Linux y CachyOS (requiere pacman)." >&2
    exit 1
fi

packages=(waybar swaync wlogout swaylock brightnessctl network-manager-applet pavucontrol blueman fuzzel jq ttf-jetbrains-mono-nerd)
missing=()
for package in "${packages[@]}"; do
    pacman -Q "$package" >/dev/null 2>&1 || missing+=("$package")
done
if ((${#missing[@]})); then
    echo "Instalando dependencias: ${missing[*]}"
    sudo pacman -S --needed "${missing[@]}"
fi

mkdir -p "$CONFIG_HOME"
for app in waybar swaync wlogout; do
    source_dir="$ROOT/config/$app"
    target_dir="$CONFIG_HOME/$app"
    [[ -d "$source_dir" ]] || continue
    if [[ -e "$target_dir" ]]; then
        backup="$target_dir.backup-$STAMP"
        cp -a "$target_dir" "$backup"
        echo "Copia anterior guardada en: $backup"
    fi
    mkdir -p "$target_dir"
    cp -a "$source_dir/." "$target_dir/"
    echo "Instalado: $target_dir"
done

echo "Listo. En Hyprland puedes iniciar Waybar y SwayNC con: waybar y swaync."
