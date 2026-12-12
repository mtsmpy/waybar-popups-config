# Waybar + popups (Hyprland / Arch)

Barra Waybar y ventanas de notificaciones y energía (SwayNC y wlogout), empaquetadas para instalarse en Arch Linux o CachyOS. Waybar usa una barra transparente con módulos separados en píldoras semitransparentes y conserva la distribución de la configuración de escritorio. La apariencia no depende de Pywal.

## Requisitos

El instalador usa `pacman` y `sudo` para instalar los paquetes que falten: `waybar`, `swaync`, `wlogout`, `swaylock`, `brightnessctl`, `network-manager-applet`, `pavucontrol`, `blueman`, `fuzzel`, `jq` y `ttf-jetbrains-mono-nerd`. Se recomienda tener Hyprland y NetworkManager configurados. Los módulos de espacios e idioma de la barra usan Hyprland.

## Instalar

Clona o descarga este directorio y ejecuta:

```sh
cd waybar-popups-dotfiles
./install.sh
```

El instalador copia las configuraciones a `~/.config/{waybar,swaync,wlogout}`. Waybar incluye `config` y `config.jsonc` sincronizados para cubrir ambas formas de inicio, además de los scripts del indicador de distribución y los accesos de red, Bluetooth y volumen. Si ya existe alguna carpeta, primero crea una copia con fecha junto a ella. No modifica la configuración de Hyprland ni agrega el inicio automático.

Después de instalar, inicia `waybar` y `swaync` desde tu configuración de Hyprland o una terminal dentro de la sesión. Los accesos de red, Bluetooth y volumen abren ventanas emergentes de Quickshell mediante `qs ipc`; necesitas esos servicios configurados en Quickshell. El botón de energía abre wlogout; requiere `systemd` para las acciones de apagar, reiniciar y suspender. El bloqueo usa swaylock.

## Descargar como ZIP

Desde GitHub: abre el repositorio, selecciona **Code → Download ZIP**, descomprime y ejecuta el instalador desde esta carpeta.

## Personalizar

Edita `config/waybar/config` y `config/waybar/style.css`. Las ventanas emergentes se configuran en `config/swaync/` y `config/wlogout/`. Para desinstalar, elimina esas tres carpetas de `~/.config`; restaura la copia `*.backup-*` si quieres recuperar una configuración anterior.

El indicador de la izquierda abre Fuzzel. El diseño usa píldoras individuales con fondo translúcido y conserva el espaciado y la posición de los módulos.
