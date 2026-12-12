# Waybar + menús emergentes (Hyprland / Arch)

Configuración de Waybar con fondo transparente y módulos en píldoras separadas. Incluye menús emergentes propios para volumen, Bluetooth y Wi-Fi, además de SwayNC para notificaciones y wlogout para cerrar sesión, suspender o apagar.

## Requisitos

- Arch Linux o CachyOS con Hyprland.
- Conexión a internet durante la instalación.
- El instalador usa `pacman` y `sudo` para instalar los paquetes que falten: Waybar, Quickshell, SwayNC, wlogout, NetworkManager, BlueZ, Fuzzel, Kitty, btop y las fuentes y utilidades necesarias.

## Instalar

Clona el repositorio y ejecuta el instalador:

```sh
git clone https://github.com/mtsmpy/waybar-popups-config.git
cd waybar-popups-config
./install.sh
```

El instalador solicita `sudo` si faltan paquetes. Antes de reemplazar configuraciones existentes, guarda una copia con fecha. Instala los menús de Quickshell en `~/.config/quickshell/waybar-popups` sin sobrescribir otras configuraciones de Quickshell.

## Iniciar Waybar y SwayNC

Para probarlos dentro de una sesión de Hyprland, abre una terminal y ejecuta `waybar`; en otra terminal ejecuta `swaync`. Para iniciarlos automáticamente en cada sesión, agrega estas líneas a la configuración de Hyprland:

```ini
exec-once = waybar
exec-once = swaync
```

Quickshell se inicia automáticamente al pulsar los módulos de volumen, Bluetooth o Wi-Fi; no hace falta añadirlo a Hyprland.

## Usar los menús emergentes

Pulsa el módulo correspondiente en Waybar:

- **Volumen:** cambia el nivel, silencia el audio y selecciona un dispositivo de salida.
- **Bluetooth:** activa o desactiva Bluetooth, busca dispositivos y permite conectarlos.
- **Wi-Fi:** activa o desactiva la radio, busca redes y permite conectarse o desconectarse.

Wi-Fi requiere que NetworkManager esté funcionando. Bluetooth requiere que BlueZ esté funcionando. Si esos servicios no están activos, puedes iniciarlos así:

```sh
sudo systemctl enable --now NetworkManager.service
sudo systemctl enable --now bluetooth.service
```

El icono de notificaciones abre SwayNC. El icono de energía abre wlogout.

## Actualizar una instalación existente

Desde la carpeta clonada:

```sh
git pull
./install.sh
```

Después reinicia Waybar o vuelve a iniciar sesión en Hyprland para cargar los cambios.

## Personalizar

- `config/waybar/config` y `config/waybar/config.jsonc`: módulos, distribución y acciones de Waybar. Mantén ambos archivos sincronizados.
- `config/waybar/style.css`: transparencia, píldoras, espaciado y tipografía.
- `config/quickshell/waybar-popups/`: apariencia y lógica de los menús emergentes.
- `config/swaync/` y `config/wlogout/`: notificaciones y menú de energía.

El indicador de la izquierda abre Fuzzel. Para recuperar una configuración anterior, usa la copia `*.backup-*` que creó el instalador.
