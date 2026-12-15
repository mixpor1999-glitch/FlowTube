import tempfile
import unittest
from pathlib import Path
from xml.etree import ElementTree
from apply import apply

class PatchTest(unittest.TestCase):
    def fixture(self, folder):
        root = Path(folder)
        src = root/'app/src/main'
        kt = src/'kotlin/dev/wahha/wtube'
        files = {
            root/'app/build.gradle.kts': 'applicationId = "dev.wahha.wtube"\nversionName = "0.31.0"\nversionCode = 54\n',
            src/'res/values/strings.xml': '<resources><string name="app_name">WTube</string></resources>',
            src/'AndroidManifest.xml': '<manifest xmlns:android="http://schemas.android.com/apk/res/android"><application android:icon="@mipmap/ic_launcher" /></manifest>',
            kt/'data/Settings.kt': '\n'.join(f'val {k}: Boolean = {v},' for k,v in [('dpiBypass','false'), ('reportWatching','true'),('showDislikes','true'),('sponsorBlock','true'),('updateCheck','true'),('liquidGlass','true'),('shorts','true')]),
            kt/'MainActivity.kt': 'WTubeApp(deepLink = deepLink, onDeepLinkHandled = { deepLink = null })'
        }
        for p,t in files.items():
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(t,encoding='utf-8')
        return root, files
    def test_success(self):
        with tempfile.TemporaryDirectory() as temp:
            root, files = self.fixture(temp)
            apply(root)
            self.assertIn('dev.flowtube.personal', (root/'app/build.gradle.kts').read_text())
            src=root/'app/src/main'
            kt=src/'kotlin/dev/wahha/wtube'
            s=(kt/'data/Settings.kt').read_text()
            for key in ['dpiBypass','liquidGlass','shorts']:
                self.assertIn(f'{key}: Boolean = true',s)
            for key in ['reportWatching','showDislikes','sponsorBlock','updateCheck']:
                self.assertIn(f'{key}: Boolean = false',s)
            self.assertIn('FlowIntro {', (kt/'MainActivity.kt').read_text())
            self.assertTrue((kt/'FlowIntro.kt').is_file())
            for p in [src/'AndroidManifest.xml',src/'res/values/strings.xml',src/'res/drawable/flowtube_icon.xml']:
                ElementTree.parse(p)
    def test_reject_wrong_version_without_writes(self):
        with tempfile.TemporaryDirectory() as temp:
            root,files=self.fixture(temp)
            gradle=root/'app/build.gradle.kts'
            gradle.write_text('wrong version')
            with self.assertRaises(ValueError): apply(root)
            for p,t in files.items():
                if p!=gradle: self.assertEqual(p.read_text(),t)
    def test_reject_missing_anchor_without_writes(self):
        with tempfile.TemporaryDirectory() as temp:
            root,files=self.fixture(temp)
            activity=root/'app/src/main/kotlin/dev/wahha/wtube/MainActivity.kt'
            activity.write_text('changed')
            with self.assertRaises(ValueError): apply(root)
            for p,t in files.items():
                if p!=activity: self.assertEqual(p.read_text(),t)
    def test_reject_second_application(self):
        with tempfile.TemporaryDirectory() as temp:
            root,_=self.fixture(temp)
            apply(root)
            with self.assertRaises(ValueError): apply(root)
if __name__=='__main__': unittest.main()
