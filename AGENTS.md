# AGENTS.md

Guía para agentes (OpenCode u otros) que trabajen en este repositorio. Leer antes de modificar cualquier archivo.

## Límites de seguridad (no negociables)

1. **`install.sh` es solo de usuario.** Debe ejecutarse sin privilegios, escribir únicamente bajo `$HOME` (incluido `$HOME/.local/state/dotfiles-backups/`) y respaldar lo que reemplace. No debe:
   - invocar ni mencionar `sudo`, `nix`, `nixos-rebuild`, `flake`, `switch`, `passwd`, `useradd`, `usermod`, `shadow`, `/etc/` ni `configuration.nix` (hay una comprobación estática más abajo);
   - tocar `/etc`, archivos del sistema, servicios de Arch/systemd ni configuración de systemd (unidades, `systemctl`, `logind`, etc.);
   - gestionar usuarios, contraseñas, grupos, permisos de administrador ni paquetes;
   - instalar paquetes con `pacman` ni ejecutar nada propio de Arch.
2. **Los paquetes y servicios del sistema son responsabilidad del usuario.** `packages.txt` y el README son documentación; `install.sh` nunca los instala ni los habilita.
3. **Secretos:** nunca versionar tokens, credenciales, contraseñas, hashes de contraseñas, claves privadas, historiales de shell, `node_modules/`, `.env` reales, `service.json` de OpenCode ni respaldos de usuario. No imprimir el contenido de `~/.config/git/credentials` ni variables con tokens. En particular, `~/.config/opencode/service.json` (contraseña local de ese servicio) no forma parte del repo.
4. **No tocar repositorios ajenos.** Este repo es independiente de `~/artix-dotfiles`, `~/nix-dotfiles`, `~/thinkpad-dotfiles` y `~/nixos`. No copiar enlaces simbólicos a `/nix/store` ni rutas `/home/h3rkr13g` en `dotfiles/`.

## Mapa del repositorio

- `dotfiles/`: árbol materializado que se copia tal cual a `$HOME` (archivos regulares, sin symlinks).
- `install.sh`: listas `DIR_ITEMS`, `FILE_ITEMS` y `TEMPLATE_ITEMS`; cualquier archivo nuevo en `dotfiles/` debe quedar cubierto por una de ellas.
- `packages.txt`: lista comentada de paquetes oficiales de Arch (`core`/`extra`), paquetes de AUR (`wlogout` y opcionales) y notas de servicios de systemd.
- `SHA256SUMS`: hashes de todos los archivos versionados excepto el propio archivo.
- `README.md`: documentación para personas (instalación, paquetes, arranque con systemd, monitores, diferencias con NixOS y con el repo de Artix).

## Convenciones de edición

- Responder al usuario en español y mantener la documentación en español.
- Conservar el estilo existente (tabs/espacios y formato de cada configuración) y evitar reformateos masivos innecesarios. No editar a mano `dotfiles/.config/hypr/noctalia.lua`, `dotfiles/.config/kitty/themes/noctalia.conf`, `dotfiles/.config/rofi/noctalia.rasi`, `dotfiles/.config/gtk-*/noctalia.css` ni los colores generados salvo que se esté reproduciendo un estado vivo concreto.
- Los scripts en `dotfiles/.local/bin/` y `dotfiles/.config/waybar/*.sh` deben conservar el bit ejecutable (`chmod 755`); `install.sh` también es ejecutable.
- Las plantillas `dotfiles/.config/qt5ct/qt5ct.conf`, `dotfiles/.config/qt6ct/qt6ct.conf` y `dotfiles/.local/state/noctalia/settings.toml` usan el placeholder `@HOME@`; no introducir rutas absolutas de usuario. `install.sh` las sustituye al copiar.
- No introducir rutas `/home/h3rkr13g`, `/nix/store/...`, `/run/current-system`, `.nix-profile` ni dependencias de Home Manager en `dotfiles/` (salvo referencias históricas en documentación o comentarios que expliquen la adaptación).
- `dotfiles/.config/opencode/.gitignore` ignora `package.json`, `package-lock.json` y a sí mismo. Esos archivos se versionan a propósito con `git add -f`; no añadir `node_modules/` ni `service.json`.
- El wallpaper activo y el avatar viven en `dotfiles/Pictures/Wallpapersf/` (nombre real de la carpeta, con la `f`). No renombrar la carpeta sin actualizar `autostart.lua`, `start-wallpaper`, `theme-menu` y `settings.toml`.
- No añadir wallpapers extra de la colección personal: solo el activo y el avatar. Si se añade un favorito a `settings.toml`, debe existir su archivo en el repo o documentarse como opcional.
- **Específico de Arch/systemd:** `dotfiles/.config/hypr/module/autostart.lua` debe mantener `dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=Hyprland` y `dotfiles/.config/sway/config` debe mantener `dbus-update-activation-environment --systemd WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP`. No volver a quitar `--systemd` (eso es propio de la variante Artix sin systemd). No introducir `elogind` ni paquetes de init alternativos en `packages.txt`/README.

## Validaciones obligatorias antes de confirmar cambios

### 1. Sintaxis y políticas de `install.sh` y scripts

```bash
cd ~/arch-dotfiles
chmod 755 install.sh
for f in install.sh dotfiles/.local/bin/* dotfiles/.config/waybar/*.sh; do
  bash -n "$f" || exit 1
done

# install.sh no debe contener tokens de sistema/privilegios
grep -nEi 'sudo|nix|/etc/|passwd|flake|rebuild|switch|configuration\.nix|useradd|usermod|chpasswd|shadow|pacman' install.sh \
  && echo 'ERROR: token prohibido en install.sh' && exit 1 || echo 'install.sh OK'

# Adaptaciones de Arch/systemd presentes
grep -Fq 'dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=Hyprland' dotfiles/.config/hypr/module/autostart.lua && echo 'autostart Arch OK'
grep -Fq 'dbus-update-activation-environment --systemd WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP' dotfiles/.config/sway/config && echo 'sway Arch OK'
```

### 2. Cobertura de `dotfiles/` por `install.sh`

Debe imprimir `faltan por cubrir: NINGUNO` y `items inexistentes: NINGUNO`. Si se añade un archivo, actualizar las listas del instalador:

```bash
python3 - <<'PY'
import os, subprocess
root = "dotfiles"
script = r'''
source <(sed -n "/^DIR_ITEMS=(/,/^)/p; /^FILE_ITEMS=(/,/^)/p; /^TEMPLATE_ITEMS=(/,/^)/p" install.sh)
printf "DIR %s\n" "${DIR_ITEMS[@]}"
printf "FILE %s\n" "${FILE_ITEMS[@]}"
printf "TPL %s\n" "${TEMPLATE_ITEMS[@]}"
'''
out = subprocess.check_output(["bash", "-c", script], text=True)
covered, dirs = set(), []
for line in out.splitlines():
    kind, item = line.split(" ", 1)
    covered.add(item)
    if kind == "DIR":
        dirs.append(item)
actual = {
    os.path.relpath(os.path.join(dp, fn), root)
    for dp, _, fns in os.walk(root) for fn in fns
}
missing = [f for f in sorted(actual) if f not in covered and not any(f.startswith(d + "/") for d in dirs)]
extra = [c for c in sorted(covered) if not os.path.exists(os.path.join(root, c))]
print("faltan por cubrir:", missing or "NINGUNO")
print("items inexistentes:", extra or "NINGUNO")
assert not missing and not extra
PY
```

### 3. Prueba real del instalador en un `HOME` temporal

Nunca probar la instalación real sobre el `$HOME` del usuario. Crear un directorio bajo `/tmp/opencode`, ejecutar `HOME="$TMP" bash ./install.sh --dry-run --no-deps`, comprobar que no crea archivos, y luego una instalación real con `--no-deps`. Verificar como mínimo:

- respaldo en `$TMP/.local/state/dotfiles-backups/...` con modo `700` (incluidos symlinks y directorios reemplazados);
- `@HOME@` sustituido por el `$TMP` real en `qt5ct.conf`, `qt6ct.conf` y `.local/state/noctalia/settings.toml` (y que no quede ningún `@HOME@` sin sustituir);
- scripts ejecutables y ausencia de `.oh-my-zsh` con `--no-deps`;
- que un segundo `install.sh --no-deps` crea otro respaldo y no deja archivos viejos en directorios reemplazados (por ejemplo, un archivo basura dentro de `.config/waybar` no debe sobrevivir);
- que `--dry-run` no modifica hashes ni crea respaldos.

### 4. Validación de configuraciones de usuario

Con `HOME` temporal y sin sesión Wayland:

```bash
# TOML (Noctalia, matugen) y JSON (Waybar, VSCodium, OpenCode)
python3 - <<'PY'
import tomllib, json, os
home = os.environ["TMP"]
for rel in [".local/state/noctalia/settings.toml", ".local/state/noctalia/state.toml",
            ".config/matugen/config.toml"]:
    with open(os.path.join(home, rel), "rb") as f:
        tomllib.load(f)
for rel in [".config/waybar/config", ".config/VSCodium/User/settings.json",
            ".config/opencode/package.json", ".config/opencode/opencode.jsonc"]:
    with open(os.path.join(home, rel), encoding="utf-8") as f:
        json.load(f)
print("TOML/JSON OK")
PY

# Noctalia: validar la configuración renderizada (idealmente con Noctalia 5.8.0 de Arch)
HOME="$TMP" XDG_STATE_HOME="$TMP/.local/state" noctalia config validate

# Rofi: parseo real de config y tema generado
HOME="$TMP" rofi -config "$TMP/.config/rofi/config.rasi" -dump-config >/dev/null
HOME="$TMP" rofi -config "$TMP/.config/rofi/config.rasi" -dump-theme >/dev/null

# Kitty: parseo real de la configuración (incluye themes/noctalia.conf)
HOME="$TMP" kitty +runpy "from kitty.config import load_config; o=load_config('$TMP/.config/kitty/kitty.conf'); print(o.font_family, o.background)"

# Matugen / theme-set (requiere matugen instalado; sin Noctalia en ejecución)
HOME="$TMP" XDG_STATE_HOME="$TMP/.local/state" "$TMP/.local/bin/theme-set" color '#33ff66'
# ...y comprobar que se regeneran gtk-3.0/matugen.css, gtk-4.0/matugen.css,
# qt5ct/colors/matugen.conf, qt6ct/colors/matugen.conf, waybar/matugen.css,
# dunst/dunstrc, rofi/noctalia.rasi, sway/colors.conf y swaylock/config.
```

Opcionalmente, si `sway`/`swayfx` y `luac` están instalados:

```bash
mkdir -p /tmp/opencode/xdg-runtime && chmod 700 /tmp/opencode/xdg-runtime
XDG_RUNTIME_DIR=/tmp/opencode/xdg-runtime WLR_BACKENDS=headless \
  WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman \
  sway -C -c "$TMP/.config/sway/config"
```

### 5. Limpieza, checksums y Git

- Buscar rutas antiguas, secretos y symlinks antes de commitear (sin imprimir credenciales):

  ```bash
  grep -RInE '/home/h3rkr13g|/nix/store|\.nix-profile|/run/current-system|ghp_|github_pat_|gho_|BEGIN [A-Z ]*PRIVATE KEY|sk-[A-Za-z0-9]{20,}' \
    dotfiles --exclude='*.ttf' --exclude='*.otf' --exclude='*.png' --exclude='*.jpg' \
    || echo 'sin coincidencias'
  find dotfiles -type l -print
  ```

  Solo deben aparecer `@HOME@` en las tres plantillas (`qt5ct.conf`, `qt6ct.conf`, `settings.toml`) y ninguna ruta `/home/h3rkr13g` ni enlaces simbólicos.

- Regenerar `SHA256SUMS` después de cualquier cambio (excluir `.git` y el propio archivo) y verificar:

  ```bash
  find . -type f ! -path './.git/*' ! -name SHA256SUMS -print0 \
    | LC_ALL=C sort -z | xargs -0 sha256sum > SHA256SUMS
  sha256sum -c SHA256SUMS >/dev/null && echo 'SHA256SUMS OK'
  ```

- Revisar `git status --short --ignored`; no debe haber `node_modules`, respaldos, historiales ni credenciales. Los archivos de `dotfiles/.config/opencode/` deben estar trackeados (`git ls-files dotfiles/.config/opencode`).
- No reescribir historia ni forzar push sin autorización explícita. Mantener commits claros y atómicos.

## Publicación

El repositorio remoto es `https://github.com/lilkrieg/arch-dotfiles` (rama `main`, público). Para autenticar se usa la credencial almacenada en `~/.config/git/credentials` mediante un helper local de Git; nunca imprimir ni pegar el token en la conversación, en archivos del repo ni en la configuración versionada.
