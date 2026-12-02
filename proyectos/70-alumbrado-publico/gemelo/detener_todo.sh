#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -d .pids ]; then
    echo "No hay servidores registrados."
    exit 0
fi

for pidfile in .pids/*.pid; do
    [ -e "$pidfile" ] || continue
    pid="$(cat "$pidfile")"
    nombre="$(basename "$pidfile" .pid)"

    if ! kill -0 "$pid" 2>/dev/null; then
        echo "$nombre ya no estaba corriendo"
        rm -f "$pidfile"
        continue
    fi

    kill "$pid" 2>/dev/null || true
    for _ in 1 2 3 4 5 6 7 8 9 10; do
        kill -0 "$pid" 2>/dev/null || break
        sleep 0.2
    done

    if kill -0 "$pid" 2>/dev/null; then
        kill -9 "$pid" 2>/dev/null || true
        echo "Detenido $nombre (PID $pid, forzado)"
    else
        echo "Detenido $nombre (PID $pid)"
    fi
    rm -f "$pidfile"
done
