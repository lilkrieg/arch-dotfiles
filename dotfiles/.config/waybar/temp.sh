#!/usr/bin/env bash
# Temperatura de la CPU en °C (resuelve el hwmon por nombre: los índices cambian)
for h in /sys/class/hwmon/hwmon*; do
    [ -r "$h/name" ] || continue
    case "$(cat "$h/name" 2>/dev/null)" in
        k10temp|cpu_thermal|coretemp|zenpower|scpi_sensors)
            t="$(cat "$h/temp1_input" 2>/dev/null)" || continue
            [ -n "$t" ] && echo $((t / 1000)) && exit 0
            ;;
    esac
done
echo "--"
