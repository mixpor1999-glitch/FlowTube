#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

git clone --branch v0.31.0 --depth 1 https://github.com/WahhaWood/wtube.git wtube

python3 apply.py wtube

git -C wtube restore -- app/src/main/kotlin/dev/wahha/wtube/data/Settings.kt

if ! (cd wtube && ./gradlew testDebugUnitTest assembleDebug -Poffline); then
    grep -h '<failure' wtube/app/build/test-results/testDebugUnitTest/TEST-*.xml || true
    exit 1
fi

cp wtube/app/build/outputs/apk/debug/app-debug.apk FlowTube-debug.apk
