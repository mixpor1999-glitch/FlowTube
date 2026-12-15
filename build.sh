


    
  
 
diff --git a/app/src/test/kotlin/dev/wahha/wtube/SettingsTest.kt b/app/src/test/kotlin/dev/wahha/wtube/SettingsTest.kt
index 6b2ae82..65e6296 100644
--- a/app/src/test/kotlin/dev/wahha/wtube/SettingsTest.kt
+++ b/app/src/test/kotlin/dev/wahha/wtube/SettingsTest.kt
@@ -45,7 +45,7 @@ class SettingsTest {
         resumePlayback = false, backgroundPlayback = false, pictureInPicture = false, ambientMode = false,
         liquidGlass = false, saveHistory = false, reportWatching = false, sponsorBlock = false,
         sponsorCategories = setOf("intro"), showDislikes = false, font = 2, textSize = 0, pureBlack = true,
-        hideWatched = true, hideWatchedRecommended = false, minDurationMinutes = 5, hideStreams = true, demoteSeen = false, membersOnly = 2, coverAccent = false, deArrow = true, updateCheck = false, dpiBypass = true,
+        hideWatched = true, hideWatchedRecommended = false, minDurationMinutes = 5, hideStreams = true, demoteSeen = false, membersOnly = 2, coverAccent = false, deArrow = true, updateCheck = false,
         gestureBrightness = false, gestureVolume = false, gestureSwapSides = true, gestureZone = 2, gestureSensitivity = 0,
         gestureRememberBrightness = true, gestureBrightnessLevel = 0.4f, gestureHaptics = false, appLanguage = "en", shorts = false,
         leftHanded = true,
diff --git a/docs/licenses/Third-party.txt b/docs/licenses/Third-party.txt
index 6269896..a8f8631 100644
--- a/docs/licenses/Third-party.txt
+++ b/docs/licenses/Third-party.txt
@@ -12,10 +12,6 @@ Libraries
 - Android desugar_jdk_libs - GPL-2.0 with Classpath Exception (Google)
 - AndroidX WebKit - Apache-2.0
 
-Blocking bypass
-- byedpi (hufrea) - MIT - https://github.com/hufrea/byedpi (bundled as native code; the full text follows)
-- ByeByeDPI (romanvht) - GPL-3.0 - https://github.com/romanvht/ByeByeDPI - the JNI entry for byedpi and the starting list of strategies.
-
 Interface ideas
 - SimpMusic (GPL-3.0) - the tab bar and design language are ported from it.
 
FLOWTUBE_PATCH
# Remove the bypass implementation and its dedicated tests, not the remaining tests.
rm -f -- wtube/app/src/androidTest/kotlin/dev/wahha/wtube/DpiEngineTest.kt \
  wtube/app/src/main/cpp/CMakeLists.txt \
  wtube/app/src/main/cpp/byedpi-jni.c \
  wtube/app/src/main/cpp/byedpi/COMMIT \
  wtube/app/src/main/cpp/byedpi/LICENSE \
  wtube/app/src/main/cpp/byedpi/conev.c \
  wtube/app/src/main/cpp/byedpi/conev.h \
  wtube/app/src/main/cpp/byedpi/desync.c \
  wtube/app/src/main/cpp/byedpi/desync.h \
  wtube/app/src/main/cpp/byedpi/error.h \
  wtube/app/src/main/cpp/byedpi/extend.c \
  wtube/app/src/main/cpp/byedpi/extend.h \
  wtube/app/src/main/cpp/byedpi/kavl.h \
  wtube/app/src/main/cpp/byedpi/main.c \
  wtube/app/src/main/cpp/byedpi/mpool.c \
  wtube/app/src/main/cpp/byedpi/mpool.h \
  wtube/app/src/main/cpp/byedpi/packets.c \
  wtube/app/src/main/cpp/byedpi/packets.h \
  wtube/app/src/main/cpp/byedpi/params.h \
  wtube/app/src/main/cpp/byedpi/proxy.c \
  wtube/app/src/main/cpp/byedpi/proxy.h \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/Dpi.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/DpiProcess.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/DpiService.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/DpiStore.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/Presets.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/Probe.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/Relay.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/Resolver.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/Route.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/Strategies.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/dpi/StrategySearch.kt \
  wtube/app/src/main/kotlin/dev/wahha/wtube/ui/settings/BypassScreen.kt \
  wtube/app/src/test/kotlin/dev/wahha/wtube/BypassRouteTest.kt \
  wtube/app/src/test/kotlin/dev/wahha/wtube/DpiPolicyTest.kt \
  wtube/app/src/test/kotlin/dev/wahha/wtube/DpiTest.kt \
  wtube/app/src/test/kotlin/dev/wahha/wtube/RelayTest.kt \
  wtube/docs/licenses/byedpi-MIT.txt \
  wtube/dpi/strategies.json \
  wtube/scripts/update-byedpi.sh
rm -rf wtube/app/src/main/cpp wtube/app/src/main/kotlin/dev/wahha/wtube/dpi wtube/dpi
# Verify source removal before attempting compilation.
if grep -R -nE 'import dev\.wahha\.wtube\.dpi|Dpi\.|dpiBypass|openBypass|LinkTarget\.Bypass' wtube/app/src/main/kotlin --include='*.kt'; then
    echo 'Unexpected bypass reference remains' >&2; exit 1
fi
if ! (cd wtube && ./gradlew testDebugUnitTest assembleDebug -Poffline); then
    grep -h '<failure' wtube/app/build/test-results/testDebugUnitTest/TEST-*.xml || true
    exit 1
fi
cp wtube/app/build/outputs/apk/debug/app-debug.apk FlowTube-debug.apk
# Fail if a bypass binary or preset accidentally survives packaging.
python3 - <<'PYAPK'
from zipfile import ZipFile
with ZipFile('FlowTube-debug.apk') as apk:
    assert apk.testzip() is None, 'APK ZIP integrity failed'
    names = apk.namelist()
    assert 'AndroidManifest.xml' in names and 'classes.dex' in names
    assert not any('byedpi' in n.lower() or n == 'assets/strategies.json' for n in names), 'Bypass assets still present'
print('APK archive OK: no ByeDPI binary or strategies asset.')
PYAPK

