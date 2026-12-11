# Waybar + popups (Hyprland / Arch)

Barra Waybar y ventanas de notificaciones y energía (SwayNC y wlogout), empaquetadas para instalarse en Arch Linux o CachyOS. La apariencia usa colores fijos para no depender de Pywal.

## Requisitos

El instalador usa `pacman` y `sudo` para instalar los paquetes que falten: `waybar`, `swaync`, `wlogout`, `swaylock`, `brightnessctl`, `network-manager-applet`, `pavucontrol`, `blueman` y `ttf-jetbrains-mono-nerd`. Se recomienda tener Hyprland y NetworkManager configurados. Los módulos de espacios e idioma de la barra usan Hyprland, y las acciones de brillo/sonido/red requieren sus servicios correspondientes.

## Instalar

Clona o descarga este directorio y ejecuta:

```sh
cd waybar-popups-dotfiles
./install.sh
```

El instalador copia las configuraciones a `~/.config/{waybar,swaync,wlogout}`. Si ya existe alguna, primero crea una copia con fecha junto a ella. No modifica la configuración de Hyprland ni agrega el inicio automático.

Después de instalar, inicia `waybar` y `swaync` desde tu configuración de Hyprland o una terminal dentro de la sesión. El botón de energía abre wlogout; requiere `systemd` para las acciones de apagar, reiniciar y suspender. El bloqueo usa swaylock.

## Descargar como ZIP

Desde GitHub: abre el repositorio, selecciona **Code → Download ZIP**, descomprime y ejecuta el instalador desde esta carpeta.

## Personalizar

Edita `config/waybar/config` y `config/waybar/style.css`. Las ventanas emergentes se configuran en `config/swaync/` y `config/wlogout/`. Para desinstalar, elimina esas tres carpetas de `~/.config`; restaura la copia `*.backup-*` si quieres recuperar una configuración anterior.

El icono del extremo izquierdo se detecta automáticamente leyendo `/etc/os-release`: Arch muestra el glifo de Arch y CachyOS muestra una `C` turquesa con tooltip “CachyOS”. El glifo oficial de CachyOS no está incluido en Nerd Fonts, así que el indicador usa esa alternativa visual.
