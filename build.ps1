# Requires Git, Python 3, JDK 21, Android SDK, and internet access for first build.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
function Check-Exit { if ($LASTEXITCODE -ne 0) { throw "Command failed (exit $LASTEXITCODE)" } }
if (Test-Path 'wtube') { throw 'Folder wtube already exists. Move it aside before building.' }
git clone --branch v0.31.0 --depth 1 https://github.com/WahhaWood/wtube.git wtube
Check-Exit
python apply.py wtube
Check-Exit
Push-Location wtube
try {
    .\gradlew.bat testDebugUnitTest assembleDebug -Poffline
    Check-Exit
    Copy-Item 'app/build/outputs/apk/debug/app-debug.apk' '../FlowTube-debug.apk'
} finally { Pop-Location }
Write-Host 'Done: FlowTube-debug.apk. Keep the source tree for future updates.'
