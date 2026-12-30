#!/usr/bin/env bash
# sensors.sh — temperaturas y brillo para el módulo custom de waybar.
#
# Los índices de /sys/class/hwmon cambian entre arranques, así que se
# resuelven por nombre (k10temp = CPU, amdgpu = GPU) en cada lectura.

set -u

hwmon_for() {
    local name="$1" f
    for f in /sys/class/hwmon/hwmon*/name; do
        [ -r "$f" ] || continue
        if [ "$(cat "$f" 2>/dev/null)" = "$name" ]; then
            printf '%s' "${f%/name}"
            return 0
        fi
    done
    return 1
}

temp_of() {
    local dir="$1" label="$2" f raw
    for f in "$dir"/temp*_input; do
        [ -r "$f" ] || continue
        raw="$(cat "$f" 2>/dev/null || echo 0)"
        printf '%s %s°C' "$label" "$(( raw / 1000 ))"
        return 0
    done
    return 1
}

out=""

if cpu_dir="$(hwmon_for k10temp)"; then
    t="$(temp_of "$cpu_dir" cpu)" && out+="$t "
fi

if gpu_dir="$(hwmon_for amdgpu)"; then
    t="$(temp_of "$gpu_dir" gpu)" && out+="$t "
fi

bl_dir="$(compgen -G "/sys/class/backlight/*" 2>/dev/null | head -1)"
if [ -n "$bl_dir" ] && [ -r "$bl_dir/brightness" ]; then
    cur="$(cat "$bl_dir/brightness" 2>/dev/null || echo 0)"
    max="$(cat "$bl_dir/max_brightness" 2>/dev/null || echo 0)"
    [ "$max" -gt 0 ] 2>/dev/null && out+="luz $(( cur * 100 / max ))%"
fi

printf '%s\n' "${out% }"
