#!/bin/bash
# Startet BO1 Zombies auf dem Pi: lokaler Server (nur auf dem Pi selbst erreichbar) und Chromium.
# Beim Schließen des Browsers endet auch der Server.
set -euo pipefail
SPIEL="${BO1_SPIEL:-$HOME/.local/share/BO1Zombies}"   # Ordner mit zone/ und main/
PORT=8443
if [ ! -d "$SPIEL/zone" ] || [ ! -d "$SPIEL/main" ]; then
    echo "Spieldateien fehlen: $SPIEL braucht die Ordner zone und main aus deiner PC-Installation." >&2
    exit 1
fi
python3 ~/bo1/src/tools/web-server.py --http --bind 127.0.0.1 --port "$PORT" \
    --game "$SPIEL" --state ~/bo1/spielstand > ~/bo1/server.log 2>&1 &
SERVER=$!
trap 'kill "$SERVER" 2>/dev/null || true' EXIT
for _ in $(seq 60); do
    curl -s -o /dev/null "http://127.0.0.1:$PORT/" && break
    kill -0 "$SERVER" 2>/dev/null || { cat ~/bo1/server.log >&2; exit 1; }
    sleep 0.5
done
if [ "${1:-}" = "--nur-server" ]; then wait "$SERVER"; exit; fi
chromium --user-data-dir="$HOME/bo1/browserprofil" --ignore-gpu-blocklist \
    --use-gl=angle --use-angle=gles-egl --app="http://localhost:$PORT/"
