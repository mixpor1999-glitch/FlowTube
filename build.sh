#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
test -f flowtube-glass.patch
if [[ -e wtube ]]; then echo 'Move existing wtube directory aside first.' >&2; exit 1; fi
git clone --branch v0.31.0 --depth 1 https://github.com/WahhaWood/wtube.git wtube
python3 apply.py wtube
git -C wtube restore -- app/src/main/kotlin/dev/wahha/wtube/data/Settings.kt
git -C wtube apply --check "$PWD/flowtube-glass.patch"
git -C wtube apply "$PWD/flowtube-glass.patch"
if grep -R -nE 'import dev\.wahha\.wtube\.dpi|Dpi\.|dpiBypass|openBypass|LinkTarget\.Bypass' wtube/app/src/main/kotlin --include='*.kt'; then
    echo 'Unexpected bypass reference remains' >&2; exit 1
fi
if ! (cd wtube && ./gradlew testDebugUnitTest assembleDebug -Poffline); then
    grep -h '<failure' wtube/app/build/test-results/testDebugUnitTest/TEST-*.xml || true
    exit 1
fi
cp wtube/app/build/outputs/apk/debug/app-debug.apk FlowTube-debug.apk
python3 - <<'PYAPK'
from zipfile import ZipFile
with ZipFile('FlowTube-debug.apk') as apk:
    assert apk.testzip() is None, 'APK ZIP integrity failed'
    names = apk.namelist()
    assert 'AndroidManifest.xml' in names and 'classes.dex' in names
    assert not any('byedpi' in n.lower() or n == 'assets/strategies.json' for n in names), 'Bypass assets still present'
print('APK archive OK: no ByeDPI binary or strategies asset.')
PYAPK
