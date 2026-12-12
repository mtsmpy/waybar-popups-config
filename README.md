# Waybar + popups (Hyprland / Arch)

Barra Waybar y ventanas de notificaciones y energía (SwayNC y wlogout), empaquetadas para instalarse en Arch Linux o CachyOS. Waybar usa una barra transparente con módulos separados en píldoras semitransparentes y conserva la distribución de la configuración de escritorio. La apariencia no depende de Pywal.

## Requisitos

El instalador usa `pacman` y `sudo` para instalar los paquetes que falten: `waybar`, `swaync`, `wlogout`, `swaylock`, `brightnessctl`, `networkmanager`, `network-manager-applet`, `pavucontrol`, `blueman`, `bluez`, `quickshell`, `fuzzel`, `jq`, `python` y `ttf-jetbrains-mono-nerd`. Se requiere Hyprland y NetworkManager; Bluetooth necesita que el servicio BlueZ esté activo.

## Instalar

Clona o descarga este directorio y ejecuta:

```sh
cd waybar-popups-dotfiles
./install.sh
```

El instalador copia las configuraciones a `~/.config/{waybar,swaync,wlogout}` y el shell de los menús a `~/.config/quickshell/waybar-popups`, sin reemplazar otra instalación de Quickshell. Waybar incluye `config` y `config.jsonc` sincronizados para cubrir ambas formas de inicio, además de los scripts de los accesos de red, Bluetooth y volumen. Si ya existe alguna carpeta administrada, primero crea una copia con fecha junto a ella. No modifica la configuración de Hyprland ni agrega el inicio automático.

Después de instalar, inicia `waybar` y `swaync` desde tu configuración de Hyprland o una terminal dentro de la sesión. Los menús propios de volumen, Bluetooth y Wi-Fi vienen incluidos y Quickshell se inicia al pulsar el módulo; no hace falta añadir una línea de inicio a Hyprland. Wi-Fi necesita NetworkManager y Bluetooth necesita el servicio BlueZ activo. El botón de energía abre wlogout; requiere `systemd` para las acciones de apagar, reiniciar y suspender. El bloqueo usa swaylock.

## Descargar como ZIP

Desde GitHub: abre el repositorio, selecciona **Code → Download ZIP**, descomprime y ejecuta el instalador desde esta carpeta.

## Personalizar

Edita `config/waybar/config` y `config/waybar/style.css`. Las ventanas emergentes se configuran en `config/swaync/` y `config/wlogout/`. Para desinstalar, elimina esas tres carpetas de `~/.config`; restaura la copia `*.backup-*` si quieres recuperar una configuración anterior.

El indicador de la izquierda abre Fuzzel. El diseño usa píldoras individuales con fondo translúcido y conserva el espaciado y la posición de los módulos.
