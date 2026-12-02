#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p .pids

zonas=(zona_s1 zona_s2 zona_s3 zona_s4 zona_s5 zona_s5b)
puertos=(8081 8082 8083 8084 8085 8086)

for i in "${!zonas[@]}"; do
    zona="${zonas[$i]}"
    puerto="${puertos[$i]}"
    pidfile=".pids/${zona}.pid"
    logfile=".pids/${zona}.log"

    if [ -f "$pidfile" ] && kill -0 "$(cat "$pidfile")" 2>/dev/null; then
        echo "${zona} ya estaba corriendo (PID $(cat "$pidfile"))"
    else
        swipl servidor.pl -- "${zona}.pl" "$puerto" >"$logfile" 2>&1 &
        echo $! >"$pidfile"
    fi

    echo "  http://localhost:${puerto}/api/salud"
    echo "  http://localhost:${puerto}/api/mapa"
done
