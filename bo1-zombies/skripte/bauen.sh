#!/bin/bash
# Baut die Browser-Version von BO1 Zombies auf dem Pi 5. Ergebnis: ~/bo1/src/build-web
# Vorher einmalig:
#   sudo apt install --no-install-recommends chromium cmake ninja-build make pkg-config python3 xz-utils git
set -euo pipefail
COMMIT=9e7098f      # geprüfter Stand des Projekts
EMSDK=3.1.57        # 3.1.52 (vom Entwickler getestet) gibt es nicht für ARM-Linux
mkdir -p ~/bo1 && cd ~/bo1
[ -d src ] || git clone https://github.com/Kurtjwest/bo1-zombies-multiplatform src
git -C src checkout -q "$COMMIT"
[ -d emsdk ] || git clone --depth 1 https://github.com/emscripten-core/emsdk
(cd emsdk && ./emsdk install "$EMSDK" && ./emsdk activate "$EMSDK")
source emsdk/emsdk_env.sh >/dev/null 2>&1
export CMAKE_BUILD_PARALLEL_LEVEL="${JOBS:-3}"
cd src && ./build-web.sh
