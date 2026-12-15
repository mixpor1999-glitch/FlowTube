#!/usr/bin/env python3
"""Apply FlowTube customizations to the WTube v0.31.0 source tree."""
# SPDX-License-Identifier: GPL-3.0-only
from pathlib import Path
import argparse
import re
import shutil

HERE = Path(__file__).resolve().parent

def replace_once(text, old, new):
    if text.count(old) != 1:
        raise ValueError(f'Expected exactly one occurrence: {old!r}')
    return text.replace(old, new, 1)

def apply(root):
    root = Path(root).resolve()
    base = root / 'app/src/main'
    kotlin = base / 'kotlin/dev/wahha/wtube'
    gradle = root / 'app/build.gradle.kts'
    strings = base / 'res/values/strings.xml'
    manifest = base / 'AndroidManifest.xml'
    settings = kotlin / 'data/Settings.kt'
    activity = kotlin / 'MainActivity.kt'
    changes = {}
    text = gradle.read_text(encoding='utf-8')
    if 'versionName = "0.31.0"' not in text or 'versionCode = 54' not in text:
        raise ValueError('Expected unmodified WTube v0.31.0')
    text = replace_once(text, 'applicationId = "dev.wahha.wtube"', 'applicationId = "dev.flowtube.personal"')
    text = replace_once(text, 'versionName = "0.31.0"', 'versionName = "0.31.0-flow.1"')
    changes[gradle] = text
    changes[strings] = replace_once(strings.read_text(encoding='utf-8'), '>WTube</string>', '>FlowTube</string>')
    changes[manifest] = replace_once(manifest.read_text(encoding='utf-8'), 'android:icon="@mipmap/ic_launcher"', 'android:icon="@drawable/flowtube_icon"')
    text = settings.read_text(encoding='utf-8')
    for field, before, after in [('dpiBypass', 'false', 'true'), ('reportWatching', 'true', 'false'), ('showDislikes', 'true', 'false'), ('sponsorBlock', 'true', 'false'), ('updateCheck', 'true', 'false')]:
        text = replace_once(text, f'val {field}: Boolean = {before},', f'val {field}: Boolean = {after},')
    for field in ('liquidGlass', 'shorts'):
        if f'val {field}: Boolean = true,' not in text:
            raise ValueError(f'Expected enabled default for {field}')
    changes[settings] = text
    changes[activity] = replace_once(activity.read_text(encoding='utf-8'),
        'WTubeApp(deepLink = deepLink, onDeepLinkHandled = { deepLink = null })',
        'FlowIntro { WTubeApp(deepLink = deepLink, onDeepLinkHandled = { deepLink = null }) }')
    extras = {kotlin/'FlowIntro.kt': HERE/'FlowIntro.kt', base/'res/drawable/flowtube_icon.xml': HERE/'flowtube_icon.xml'}
    for dest in extras:
        if dest.exists(): raise ValueError(f'Unexpected existing file: {dest}')
    # Validate the entire patch before writing any file.
    for path, value in changes.items():
        path.write_text(value, encoding='utf-8')
    for dest, source in extras.items():
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, dest)
    print('FlowTube: 5 source files updated, 2 new files added.')

if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('source', type=Path)
    apply(p.parse_args().source)
