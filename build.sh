#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ -e wtube ]]; then echo 'Move existing wtube directory aside first.' >&2; exit 1; fi
git clone --branch v0.31.0 --depth 1 https://github.com/WahhaWood/wtube.git wtube
python3 apply.py wtube
(cd wtube && ./gradlew testDebugUnitTest assembleDebug -Poffline)
cp wtube/app/build/outputs/apk/debug/app-debug.apk FlowTube-debug.apk
