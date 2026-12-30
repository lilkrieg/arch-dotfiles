# arch-dotfiles

Dotfiles de usuario para **Arch Linux** que reproducen el escritorio Hyprland actual: **Hyprland 0.57.2 + Noctalia 5.8.0** (fondo de pantalla, paleta y plantillas de tema) **+ Waybar + Dunst + Rofi + Kitty + Matugen**, con estética retro IBM VGA (fuente `PxPlus IBM VGA8`), iconos `Papirus-Dark`, cursores `breeze_cursors`, tema GTK `adw-gtk3-dark`, Qt con `qt5ct`/`qt6ct`, y la paleta verde Noctalia (`#cdc991`).

> **Regla de seguridad principal:** [`install.sh`](./install.sh) solo instala dotfiles dentro de `$HOME`. No usa privilegios de administrador, no instala paquetes, no toca `/etc`, no modifica usuarios ni contraseñas y no configura servicios del sistema. Los paquetes necesarios están en [`packages.txt`](./packages.txt) y se instalan aparte con `pacman`/AUR.

## Contenido del repositorio

| Ruta | Qué es |
| --- | --- |
| `install.sh` | Instalador seguro de usuario con respaldo previo, `--dry-run`, `--no-deps` y `--help`. |
| `dotfiles/` | Dotfiles ya materializados y listos para copiar en `$HOME` (archivos regulares, sin enlaces a `/nix/store`). |
| `packages.txt` | Lista comentada de paquetes oficiales de Arch (`core`/`extra`), paquetes de AUR y servicios de systemd. |
| `AGENTS.md` | Reglas y validaciones para agentes que editen este repositorio. |
| `SHA256SUMS` | Huellas SHA-256 de todos los archivos versionados (excepto el propio archivo). |
| `README.md` | Este documento. |

## Instalación de los dotfiles

Requisitos mínimos: `bash`, utilidades básicas de `coreutils` y, si no se usa `--no-deps`, `git` con acceso a GitHub. Los programas de escritorio (Hyprland, Noctalia, Waybar, Kitty, Rofi, Matugen, etc.) deben estar instalados en el sistema; el instalador no los instala, solo avisa si faltan.

```bash
git clone https://github.com/lilkrieg/arch-dotfiles.git ~/arch-dotfiles
cd ~/arch-dotfiles

# 1) Ver qué haría sin escribir nada
./install.sh --dry-run

# 2) Instalar (clona oh-my-zsh y sus plugins si faltan)
./install.sh

# Alternativa sin red ni dependencias de zsh
./install.sh --no-deps
```

Opciones:

```text
--dry-run   Muestra lo que haría sin escribir ni clonar nada.
--no-deps   No clona oh-my-zsh ni sus plugins.
-h, --help  Muestra la ayuda.
```

### Qué hace `install.sh`

- Se niega a ejecutarse como `root` y exige un `HOME` válido con permisos de escritura.
- Verifica que todos los archivos de origen existan y que las plantillas contengan `@HOME@` antes de modificar nada.
- Si el destino ya existe, lo mueve primero a un respaldo privado (modo `700`) dentro de `$HOME`.
- Copia los dotfiles y personaliza `@HOME@` con tu `$HOME` real en `qt5ct.conf`, `qt6ct.conf` y `~/.local/state/noctalia/settings.toml`.
- Actualiza la caché de fuentes del usuario con `fc-cache` si está disponible.
- Clona `oh-my-zsh`, `zsh-autosuggestions` y `fast-syntax-highlighting` dentro de `~/.oh-my-zsh` solo si faltan (se omite con `--no-deps`).
- Comprueba comandos de runtime (`hyprctl`, `noctalia`, `waybar`, `dunst`, `rofi`, `kitty`, `swaybg`, `swaylock`, `swayidle`, `wlogout`, `grim`, `slurp`, `wl-copy`, `wl-paste`, `cliphist`, `jq`, `notify-send`, `playerctl`, `brightnessctl`, `matugen`, `zsh`, `git`, `fc-cache`) y muestra un aviso con los que falten, sin instalar nada.

### Qué NO hace `install.sh`

- No usa `sudo` ni privilegios de administrador.
- No instala paquetes ni modifica el perfil del sistema.
- No toca `/etc`, ni servicios de Arch/systemd, ni configuración de sesión/display manager.
- No crea, modifica ni desbloquea usuarios, contraseñas, grupos o `sudoers`.
- No descarga nada aparte de los tres repositorios de zsh indicados (y con `--no-deps` no hace ninguna petición de red).
- No borra respaldos anteriores.
- No reemplaza el directorio completo `~/.local/state/noctalia`: solo instala `settings.toml` y `state.toml` (el resto del estado de Noctalia se conserva).

### Respaldos

Cada ejecución real que reemplace algo crea un directorio privado (modo `700`):

```text
~/.local/state/dotfiles-backups/<AAAAMMDD-HHMMSS>-<pid>/
```

Dentro se guarda cada ruta reemplazada conservando su ruta relativa a `$HOME`. Los symlinks se mueven como symlinks y los directorios completos se mueven enteros. Para restaurar un elemento:

```bash
BK="$HOME/.local/state/dotfiles-backups/<timestamp>-<pid>"

# Ejemplo: restaurar el directorio hypr anterior
rm -rf "$HOME/.config/hypr"
cp -a "$BK/.config/hypr" "$HOME/.config/hypr"
```

Los directorios que se reemplazan completos son: `.config/hypr`, `.config/sway`, `.config/waybar`, `.config/kitty`, `.config/rofi`, `.config/matugen`, `.config/dunst`, `.config/swaylock`, `.config/gtk-3.0`, `.config/gtk-4.0`, `.config/qt6ct`, `.config/qt5ct`, `.config/nvim`, `.config/yazi`, `.config/cava`, `.config/bat`, `.config/btop`, `.config/lazygit`, `.config/fastfetch`, `.config/opencode` y `.config/quickshell`. Los demás elementos se respaldan archivo por archivo.

## Qué incluye `dotfiles/`

### Hyprland

- `.config/hypr/hyprland.lua`: carga los módulos, regla de blur para `qsbar` y `require("noctalia").apply_theme()`.
- `.config/hypr/module/autostart.lua`: crea `~/ScreenShotsss` y `~/Pictures/Screenshots`; arranca `swaybg` con el wallpaper activo, `noctalia`, `waybar`, `dunst`, `nm-applet --indicator`, el agente Polkit (`~/.local/bin/polkit-agent`), exporta el entorno a D-Bus y systemd con `dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=Hyprland` y lanza `swayidle` con `swaylock -f -c 0d0d0d`.
- `.config/hypr/module/env.lua`: variables de toolkit/XDG/Qt (sin duplicados; `QT_QPA_PLATFORMTHEME=qt6ct`, `XCURSOR_SIZE=24`, `HYPRCURSOR_SIZE=24`).
- `.config/hypr/module/binds.lua`: atajos reales del escritorio. `SUPER+SHIFT+M` abre Rofi (`rofi -show drun`), `SUPER+Return` abre Kitty, `SUPER+B` Librewolf, `SUPER+E` Dolphin, `SUPER+M` Spotify, `SUPER+ESC` wlogout, `SUPER+L` swaylock, capturas con `grim`/`slurp`, multimedia con `wpctl`/`brightnessctl`/`playerctl`, `SUPER+CTRL+space` alterna flotante y redimensiona a 1430×900.
- `.config/hypr/module/decorations.lua`: gaps 4, sin bordes (`border_size=0`), `rounding=0`, opacidad 0.88, blur suave, animaciones y curvas.
- `.config/hypr/module/monitors.lua`: configuración de los monitores del escritorio original:
  - `DP-1`: `1920x1080@164`, posición `0x410`, `bitdepth=10`.
  - `HDMI-A-1`: `1920x1080@200`, posición `1920x0`, `transform=1` (vertical).
  - Workspaces 1–7 persistentes en `DP-1`, 8–9 en `HDMI-A-1`; `kb_layout=us`; `epic-mouse-v1` con `sensitivity=-1`.
- `.config/hypr/noctalia.lua`: tema activo generado por Noctalia (bordes, grupo y groupbar). No editar a mano si se usa la regeneración de Noctalia.

### Noctalia 5.8.0 (wallpaper, paleta y plantillas)

La configuración real vive en `~/.local/state/noctalia/` (no en `~/.config/noctalia`, que está vacío):

- `settings.toml` (`config_version = 20`): tema `dark`, `source = "wallpaper"`, `wallpaper_scheme = "m3-content"`, fuente `PxPlus IBM VGA8`, `ui_scale = 0.95`, avatar en `~/Pictures/Wallpapersf/wallhaven-6l75xq.jpg`, wallpaper activo `~/Pictures/Wallpapersf/jeremy-hynes-_RnbxS6vUb8-unsplash.jpg` en `default`, `last`, `DP-1` y `HDMI-A-1`. La barra propia de Noctalia está desactivada (`[bar.default] enabled = false`) porque la barra visible es Waybar; las notificaciones de Noctalia también (`enable_daemon = false`) porque el daemon es Dunst; dock, desktop widgets y OSD desactivados. Las plantillas activas son las mismas del escritorio original (`btop`, `cava`, `emacs`, `gtk3`, `gtk4`, `hyprland`, `kcolorscheme`, `kitty`, `qt`, `sway` y las comunitarias `opencode`, `spicetify`, `tauon`, `telegram`, `gimp`, `lazyvim`, `neovim`, `rofi`, `bat`, `konsole`, `lazygit`, `starship`).
- `state.toml`: estado de anotador, migraciones de seguridad y plantillas aplicadas.
- En `settings.toml` se reemplazó la ruta absoluta del usuario por `@HOME@` (el instalador la resuelve). La lista de favoritos se recortó al wallpaper activo incluido en el repo, porque los demás wallpapers favoritos no se versionan. Para añadir más, copia tus imágenes a `~/Pictures/Wallpapersf` y selecciónalas desde Noctalia o vuelve a añadirlas a favoritos.
- También se incluyen las salidas generadas que usa el escritorio para que el primer arranque se vea igual antes de que Noctalia regenere nada: `rofi/noctalia.rasi`, `gtk-3.0/{gtk,noctalia,colors,noctalia-extensions,matugen}.css`, `gtk-4.0/{...}.css`, `qt5ct/colors/noctalia.conf`, `qt6ct/colors/noctalia.conf`, `kitty/themes/noctalia.conf`, `sway/noctalia`, `hypr/noctalia.lua`, `btop/themes/noctalia.theme`, `cava/themes/noctalia`, `bat/themes/noctalia.tmTheme`, `lazygit/themes/noctalia.yml`, `yazi/flavors/noctalia.yazi`, `nvim/colors/noctalia.lua`, `starship.toml` y `opencode/themes/matugen.json`.
- En Arch, Noctalia se instala desde `extra` (`noctalia 5.8.0-1`). La configuración usa `config_version = 20`, que es la versión vigente en 5.8.0 y no requiere migraciones; `noctalia config validate` sirve para comprobarla. Si actualizas Noctalia en el futuro, revisa las notas de la versión por si introducen migraciones nuevas.

### Waybar, Rofi, Dunst, Kitty y Sway

- **Waybar:** `~/.config/waybar/{config,style.css,matugen.css,kblayout.sh,sensors.sh,temp.sh}`. La config es la original: `output: ["eDP-1", "DP-1"]`, barra inferior de 26 px, márgenes laterales de 405 px (pensados para 1920 px de ancho), módulos `hyprland/workspaces`, `hyprland/window`, reloj, idioma (`hyprctl -j devices | jq`), bandeja, batería, red y energía; `style.css` usa `Libertinus Mono`/`JetBrainsMono Nerd Font` e importa `matugen.css`. `sensors.sh` y `temp.sh` se conservan como scripts vivos extra (no están referenciados por la config actual de Waybar).
- **Rofi:** `config.rasi` (fuente `PxPlus IBM VGA8 11`, iconos `Papirus-Dark`, `@theme "noctalia.rasi"`) y `noctalia.rasi` generado por Noctalia (esquinas 8 px, paleta verde).
- **Dunst:** `dunstrc` generado por Matugen.
- **Kitty:** `kitty.conf` (incluye `themes/noctalia.conf`), `themes/noctalia.conf`, `themes/matugen.conf` y `current-theme.conf` (tema «Sequoia Monochrome Dark» presente en el escritorio original; `kitty.conf` no lo incluye).
- **Sway (respaldo):** `.config/sway/{config,colors.conf,noctalia,outputs.conf}`. Es la configuración viva del escritorio adaptada a Arch: mantiene `dbus-update-activation-environment --systemd WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP`, usa el agente Polkit y los scripts propios mediante `~/.local/bin/...` e `include ~/.config/sway/noctalia`. `outputs.conf` replica los monitores de `monitors.lua` (`DP-1` horizontal + `HDMI-A-1` vertical). La sesión activa del escritorio original es Hyprland; Sway queda como alternativa y su config usa directivas de **SwayFX** (`corner_radius`, `blur`, `layer_effects`, etc.). El paquete `sway` de Arch (`extra`) es Sway estándar; para usar esta config tal cual necesitas SwayFX (`swayfx` desde AUR) o adaptar esas directivas.
- **Swaylock / Swayidle:** `swaylock/config` y los timeouts de `autostart.lua` (bloqueo a los 20 min, apagado de pantalla a los 25 min, bloqueo antes de suspender).

### Tema, GTK y Qt

- **Matugen:** `.config/matugen/config.toml` con `prefer = "closest-to-fallback"` y `fallback_color = "#cdc991"`; `presets.tsv` (`Noctalia Green`, `IBM Amber`, `Phosphor`, `Ice Blue`, `VGA White`, `Rose`) y plantillas en `.config/matugen/templates/` (`dunst.conf`, `gtk.css`, `qt.conf`, `rofi.rasi`, `sway.conf`, `swaylock.conf`, `waybar.css`). Matugen escribe `sway/colors.conf`, `waybar/matugen.css`, `dunst/dunstrc`, `rofi/noctalia.rasi`, `gtk-3.0/matugen.css`, `gtk-4.0/matugen.css`, `qt5ct/colors/matugen.conf`, `qt6ct/colors/matugen.conf` y `swaylock/config`.
- **GTK 3/4:** `settings.ini` (tema `adw-gtk3-dark`, iconos `Papirus-Dark`, fuente `PxPlus IBM VGA8 10`, cursores `breeze_cursors`), `fallback.css`, `matugen.css`, `noctalia.css`, `colors.css`, `noctalia-extensions.css` y `gtk.css` (importa `fallback.css`, `matugen.css` y `noctalia.css`; `* { border-radius: 0; }`).
- **Qt:** `qt5ct/qt5ct.conf` y `qt6ct/qt6ct.conf` (plantillas con `@HOME@`; esquema `colors/matugen.conf`, `Fusion`, `Papirus-Dark`, fuente `PxPlus IBM VGA8,11`), `qt6ct/style-colors.conf` y esquemas `colors/noctalia.conf` en ambos.
- **Extras:** `.config/kded6rc` (evita que Plasma pise GTK y conserva `PlasmaBrowserIntegration`), `.gtkrc-2.0` (`adw-gtk3-dark`, `Papirus-Dark`, `breeze_cursors`, `PxPlus IBM VGA8 10`), `.Xresources` y `.icons/default/index.theme` (hereda `breeze_cursors`).

### Shell, aplicaciones y archivos auxiliares

- **Shell:** `.zshrc` portable con Oh My Zsh (`git`, `zsh-autosuggestions`, `fast-syntax-highlighting`), Starship, zoxide, PATH a `~/.local/bin`, `~/.spicetify` y `~/go/bin`, eza/bat/aliases de git; sin aliases de NixOS ni `.nix-profile`. `.config/starship.toml` usa la paleta `noctalia`.
- **Aplicaciones:** Neovim/LazyVim (`.config/nvim`), Yazi, CAVA, bat, btop, lazygit, fastfetch, VSCodium (`.config/VSCodium/User/settings.json`; `qt-core.additionalQtPaths` apunta a `/usr/lib/qt6/bin/qtpaths`, ruta de Arch), OpenCode (`.config/opencode`: `opencode.jsonc`, `package.json`, `package-lock.json`, `themes/matugen.json`; sin `node_modules`) y Quickshell (`.config/quickshell/shell.qml`, archivo vivo original; Noctalia usa su propio shell).
- **Asociaciones:** `.config/mimeapps.list` (nvim, dolphin, tauon, nsxiv, librewolf, telegram, vesktop, okular).
- **Fuentes incluidas:** `.local/share/fonts/PxPlus_IBM_VGA8.ttf` y `.local/share/fonts/LibertinusMono-Regular.otf` (archivos regulares, no symlinks). `JetBrains Mono Nerd Font` y `Nerd Fonts Symbols` vienen de paquetes (`ttf-jetbrains-mono-nerd`, `ttf-nerd-fonts-symbols`).
- **Wallpapers incluidos:** `Pictures/Wallpapersf/jeremy-hynes-_RnbxS6vUb8-unsplash.jpg` (wallpaper activo, 17.6 MB) y `Pictures/Wallpapersf/wallhaven-6l75xq.jpg` (avatar de Noctalia, 442 KB). Se conserva el nombre real de la carpeta (`Wallpapersf`) porque así lo usan `autostart.lua`, `start-wallpaper`, `theme-menu` y `settings.toml`. No se incluyen los demás wallpapers de la colección original (la carpeta real tiene cientos de MB).

### Scripts en `.local/bin`

| Script | Uso |
| --- | --- |
| `theme-set image <ruta>` | Cambia el wallpaper, regenera la paleta con Matugen, sincroniza el wallpaper con Noctalia si está corriendo y recarga el escritorio. |
| `theme-set color <#rrggbb>` | Regenera la paleta desde un color con Matugen. |
| `theme-set preset <nombre>` | Aplica un preset de `presets.tsv`. |
| `theme-menu` | Menú Rofi con presets y wallpapers de `~/Pictures/Wallpapersf`. |
| `theme-reload` | Recarga Hyprland (`hyprctl reload`) o Sway si hay sesión activa, Waybar (`SIGUSR2`) y Dunst. |
| `screenshot [full\|region\|clipboard]` | Captura con `grim`/`slurp` y copia con `wl-copy` en `~/Pictures/Screenshots`. |
| `clipboard-history` | Historial de portapapeles con `cliphist` y Rofi. |
| `power-menu` | Menú Rofi de bloqueo, cierre de sesión, suspensión, reinicio y apagado; usa `loginctl` (systemd-logind) y recurre a `systemctl` si faltara. |
| `start-wallpaper` | Arranca `swaybg` con el último wallpaper usado o con el wallpaper activo incluido en `~/Pictures/Wallpapersf`. |
| `polkit-agent` | Lanza el primer agente Polkit instalado (`/usr/lib/polkit-kde-authentication-agent-1`, `polkit-gnome`, etc.). |

Los scripts asumen que sus dependencias están en `PATH`; no usan rutas de Nix Store. `polkit-agent` busca primero las rutas estándar de Arch (`/usr/lib/polkit-kde-authentication-agent-1`, que provee `polkit-kde-agent`) y luego nombres en `PATH`.

## Paquetes y dependencias

El instalador no instala paquetes. La lista completa y comentada está en [`packages.txt`](./packages.txt). Resumen:

- **Repositorios oficiales de Arch (`core`/`extra`):** `hyprland` (`0.57.2-6`, provee `start-hyprland`), `noctalia` (`5.8.0-1`), `quickshell` (`0.3.2-1`), `waybar`, `dunst`, `rofi`, `kitty`, `swaybg`, `swaylock`, `swayidle`, `grim`, `slurp`, `wl-clipboard`, `cliphist`, `xdg-desktop-portal`, `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk`, `pipewire`, `pipewire-pulse`, `wireplumber`, `pavucontrol`, `networkmanager`, `network-manager-applet`, `polkit-kde-agent` (provee `/usr/lib/polkit-kde-authentication-agent-1`), `dbus`, `upower`, `power-profiles-daemon`, `lm_sensors`, `libnotify`, `playerctl`, `brightnessctl`, `jq`, `adw-gtk-theme`, `papirus-icon-theme`, `breeze-cursors`, `qt5ct`, `qt6ct`, `qt6-base`, `ttf-jetbrains-mono-nerd`, `ttf-nerd-fonts-symbols`, `noto-fonts`, `ttf-dejavu`, `noto-fonts-emoji`, `zsh`, `git`, `starship`, `zoxide`, `eza`, `fzf`, `fd`, `bat`, `btop`, `cava`, `yazi`, `neovim`, `fastfetch`, `matugen` (`4.2.0-1`), `opencode`, `tauon-music-box`, `librewolf`, `dolphin`, `nsxiv`, `okular`, `mpv`, `telegram-desktop`.
- **AUR:** `wlogout` (`1.2.2-0`) es el menú de sesión del atajo `SUPER+ESC` (si no lo instalas, ese atajo no funciona; puedes usar `power-menu` con Rofi como alternativa). Opcionales: `spotify` (atajo `SUPER+M`), `vesktop-bin` o `vesktop` (asociación `discord`), `vscodium-bin` (config en `~/.config/VSCodium`) y `swayfx` (`0.6.1-2`, solo si quieres usar la sesión de respaldo Sway con su config SwayFX; `sway` en `extra` es Sway estándar). Instálalos con tu helper de AUR habitual.
- **No se usa `elogind`:** Arch usa `systemd` y `systemd-logind` (que aporta `loginctl` y la gestión de sesiones/energía). `dbus` es el broker de D-Bus del sistema. `matugen`, `opencode` y `tauon-music-box` ya están en `extra` (no hace falta AUR ni repositorios extra).
- **Servicios de systemd:** no los instala ni habilita `install.sh`; se activan aparte (ver la sección siguiente).

Instalación de ejemplo de los paquetes oficiales (revísala antes; no la ejecuta `install.sh`):

```bash
sudo pacman -S --needed $(grep -v '^#' packages.txt | grep -v '^$' | grep -v '^aur:')
```

## Arranque en Arch Linux (systemd)

Este repositorio está pensado para Arch Linux con systemd. Los dotfiles no incluyen unidades de systemd ni configuración del sistema; solo usan los servicios estándar de Arch.

1. **Instala los paquetes** de `packages.txt` (oficiales con `pacman` y `wlogout` desde AUR si quieres el atajo `SUPER+ESC`).
2. **Activa los servicios** (una sola vez):
   - **Sistema** (como root): `NetworkManager.service` (red y `nm-applet`), `upower.service` (batería/energía) y, si lo usas, `power-profiles-daemon.service`. D-Bus y `systemd-logind` ya están activos con systemd; no instales `elogind`.
     ```bash
     sudo systemctl enable --now NetworkManager.service upower.service
     sudo systemctl enable --now power-profiles-daemon.service   # opcional
     ```
   - **Usuario** (sin root): PipeWire y WirePlumber para audio (`wpctl`, `pavucontrol`, módulo de volumen de Waybar).
     ```bash
     systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service
     ```
   - `xdg-desktop-portal` y `xdg-desktop-portal-hyprland` se activan por D-Bus al iniciar la sesión Hyprland; no necesitan `enable` manual.
3. **Inicia sesión en Hyprland:**
   - Desde un display manager (SDDM, LightDM, greetd, etc.): elige la sesión **Hyprland** (`hyprland.desktop`, provista por el paquete `hyprland`).
   - Desde una TTY: ejecuta `start-hyprland` (lo provee `hyprland`; también puedes usar `Hyprland`). La sesión original se inicia con `start-hyprland`.
4. **Autostart:** al entrar en Hyprland, `~/.config/hypr/module/autostart.lua` arranca `swaybg` con el wallpaper activo, `noctalia`, `waybar`, `dunst`, `nm-applet`, el agente Polkit (`~/.local/bin/polkit-agent`), ejecuta `dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=Hyprland` y lanza `swayidle`. El paquete `swaylock` ya incluye `/etc/pam.d/swaylock`.
5. **Cierra sesión y vuelve a entrar** después de instalar los dotfiles. Si ya había una sesión de Hyprland abierta, `hyprctl reload` recarga la configuración, pero los procesos de autostart solo se lanzan al iniciar sesión.

Notas:

- El `polkit-agent` de `autostart.lua` usa el helper `~/.local/bin/polkit-agent`, que ejecuta `/usr/lib/polkit-kde-authentication-agent-1` (paquete `polkit-kde-agent`) o el primer agente disponible en `PATH`.
- `power-menu` usa `loginctl` (systemd-logind) para suspender, reiniciar y apagar, y recurre a `systemctl` solo si `loginctl` no existe.
- `dbus-update-activation-environment --systemd` exporta `WAYLAND_DISPLAY` y `XDG_CURRENT_DESKTOP=Hyprland` al entorno de systemd y D-Bus del usuario, para que los servicios activados por D-Bus (portal, notificaciones, etc.) hereden la sesión Wayland. En Arch el bus de usuario de systemd está disponible por defecto. Si usas `uwsm` u otro gestor de sesión, revisa que esas variables también lleguen a D-Bus.

## Ajustes de hardware y portabilidad

- **Monitores:** `~/.config/hypr/module/monitors.lua` está fijado a los monitores del escritorio original (`DP-1` 1920x1080@164 en `0x410` con `bitdepth=10`, y `HDMI-A-1` 1920x1080@200 en `1920x0` con `transform=1`, más `epic-mouse-v1` con `sensitivity=-1`). Si tus monitores u orientación son otros:
  1. Consulta los nombres con `hyprctl monitors`.
  2. Edita `~/.config/hypr/module/monitors.lua` (y `~/.config/sway/outputs.conf` si vas a usar Sway).
  3. Ajusta `"output"` y los márgenes (`margin-left`/`margin-right`: 405 px) en `~/.config/waybar/config` si tu pantalla no es de 1920 px de ancho.
- **Noctalia:** los widgets de lockscreen en `settings.toml` están definidos para `DP-1`, `HDMI-A-1` y `DP-2`; en otros monitores simplemente no se muestran los que no correspondan. El avatar y el wallpaper están en `~/Pictures/Wallpapersf`; si tu usuario no se llama `h3rkr13g`, el instalador resuelve `@HOME@` automáticamente.
- **Waybar:** `sensors.sh` está pensado para sensores `k10temp` (CPU AMD) y `amdgpu` (GPU AMD); en otro hardware devuelve lo que encuentre o queda vacío. No está referenciado por la config actual.
- **Portátil:** este repo reproduce el escritorio de torre (`DP-1` + `HDMI-A-1`). En un portátil tendrás que ajustar `monitors.lua`, `outputs.conf` y probablemente el módulo de batería de Waybar (solo aparece si hay batería).
- **Wallpapers:** el repo solo incluye el wallpaper activo y el avatar. Puedes añadir tus propios fondos a `~/Pictures/Wallpapersf` y seleccionarlos en Noctalia; no es necesario versionarlos.
- **Si cambias de `$HOME`:** vuelve a ejecutar `./install.sh --no-deps` para regenerar las rutas `@HOME@` en `qt5ct.conf`, `qt6ct.conf` y `settings.toml`.

## Diferencias respecto a la sesión original (NixOS + Home Manager) y al repo de Artix

Este repositorio es independiente de `~/nix-dotfiles`, `~/nixos` y `~/artix-dotfiles`. Para que sea portable en Arch se hicieron estos ajustes, sin cambiar el aspecto visual:

- No se incluyen `.config/environment.d/10-home-manager.conf`, unidades de systemd, `fontconfig` generado por Home Manager ni enlaces a `/nix/store`; todos los archivos son regulares. Tampoco se incluyen unidades propias: se usan los servicios estándar de Arch.
- `.config/hypr/module/autostart.lua`: el wallpaper usa `$HOME/Pictures/Wallpapersf/...`, el agente Polkit usa `$HOME/.local/bin/polkit-agent` y se mantiene `dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=Hyprland` (igual que la sesión original NixOS; en Artix se quitaba `--systemd`). El resto de comandos y timeouts son los vivos.
- `.config/hypr/module/env.lua`: se eliminaron las líneas duplicadas (`QT_QPA_PLATFORM`, `XDG_CURRENT_DESKTOP`) sin cambiar las variables efectivas.
- `.config/sway/config`: mantiene `dbus-update-activation-environment --systemd WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP`, usa el agente Polkit y los demás scripts propios vía `~/.local/bin/...` e `include ~/.config/sway/noctalia`; `outputs.conf` se adaptó a los monitores actuales.
- `.zshrc`: sin aliases `nixos-rebuild`/`update`/`supdate` ni `.nix-profile`; el resto es el `.zshrc` portable del repo anterior. Los completions del sistema se cargan desde `/usr/share/zsh/site-functions` (ruta estándar de Arch).
- `.local/bin/power-menu`: usa `loginctl` (systemd-logind) con alternativa `systemctl`.
- `.local/bin/polkit-agent`: sin rutas `/run/current-system`; busca `/usr/lib/polkit-kde-authentication-agent-1` (Arch).
- `.local/bin/start-wallpaper`, `theme-menu`, `theme-set`: usan `~/Pictures/Wallpapersf` y el wallpaper activo; `theme-set` sincroniza el wallpaper con Noctalia si está corriendo; `theme-reload` añade `hyprctl reload`.
- `.config/VSCodium/User/settings.json`: `qtpaths` apunta a `/usr/lib/qt6/bin/qtpaths` (Arch) en lugar de `/run/current-system/sw/bin/qtpaths`.
- Respecto a `artix-dotfiles`: se restauró `--systemd` en `autostart.lua` y `sway/config`; se sustituyó la lista de paquetes Artix/OpenRC por paquetes oficiales de Arch (`core`/`extra`) y AUR (`wlogout`), sin `elogind`/`artix-archlinux-support`; `matugen`, `opencode` y `tauon-music-box` ya son oficiales en `extra`; se documentan los servicios de systemd en lugar de los init de Artix; y se actualizó la referencia a Noctalia `5.8.0` (desde `extra`).
- No se incluyen secretos, credenciales, historiales, `node_modules` ni archivos de estado ajenos al tema (por ejemplo, el `service.json` de OpenCode o el historial de notificaciones de Noctalia). Los únicos archivos de `~/.local/state/noctalia` versionados son `settings.toml` y `state.toml`.

## Validación rápida

```bash
cd ~/arch-dotfiles
bash -n install.sh
for f in install.sh dotfiles/.local/bin/* dotfiles/.config/waybar/*.sh; do bash -n "$f"; done
./install.sh --dry-run --no-deps
sha256sum -c SHA256SUMS
```

Prueba del instalador en un `HOME` temporal (nunca sobre el `$HOME` real durante el desarrollo):

```bash
TMP="$(mktemp -d /tmp/opencode/arch-test.XXXXXX)"
HOME="$TMP" ./install.sh --dry-run --no-deps
HOME="$TMP" ./install.sh --no-deps
grep -n "$TMP" "$TMP/.config/qt5ct/qt5ct.conf" "$TMP/.config/qt6ct/qt6ct.conf" \
  "$TMP/.local/state/noctalia/settings.toml"
ls -l "$TMP/.local/state/dotfiles-backups"
```

## Seguridad

- No hay secretos, tokens, contraseñas, hashes de contraseñas ni historiales de shell en el repositorio.
- No se versionan `node_modules/` ni credenciales. Los archivos `package.json`, `package-lock.json` y `.gitignore` de `dotfiles/.config/opencode/` se versionan a propósito (con `git add -f` si se reimporta el repo) porque forman parte de la configuración de OpenCode.
- Los respaldos que genere el instalador se quedan solo en tu `$HOME`, dentro de `~/.local/state/dotfiles-backups/`.
