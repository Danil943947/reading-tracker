"""Zero-dependency static sanity check (not a Flutter analyzer substitute)."""
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parent.parent
problems = []
files = [*root.glob('lib/**/*.dart'), *root.glob('test/**/*.dart')]
for source in files:
    text = source.read_text(encoding='utf-8')
    for imported in re.findall(r"^import\s+['\"]([^'\"]+)['\"]", text, re.M):
        if imported.startswith('package:reading_tracker/'):
            target = root / 'lib' / imported.removeprefix('package:reading_tracker/')
        elif imported.startswith('.'):
            target = source.parent / imported
        else:
            continue
        if not target.is_file():
            problems.append(f'{source.relative_to(root)}: missing import {imported}')

manifest = (root / 'android/app/src/main/AndroidManifest.xml').read_text()
gradle = (root / 'android/app/build.gradle.kts').read_text()
pubspec = (root / 'pubspec.yaml').read_text()
if 'version: 1.0.0+1' not in pubspec:
    problems.append('Incorrect pubspec version')
if 'kz.danilkozlov.readingtracker' not in gradle:
    problems.append('Android namespace/applicationId missing')
if 'signingConfigs.getByName("debug")' in gradle:
    problems.append('Release signing still uses debug key')
if 'android:label="Reading Tracker"' not in manifest:
    problems.append('Android app name not applied')
for secret in [root / 'android/key.properties', *root.glob('**/*.jks'), root / 'env/real.json']:
    if secret.exists():
        problems.append(f'Private key/environment file must not be packaged: {secret.relative_to(root)}')

count = sum(len(re.findall(r'\btest(?:Widgets)?\s*\(', p.read_text())) for p in root.glob('test/**/*.dart'))
print(f'Inspected {len(files)} Dart source/test files, found approximately {count} test declarations.')
if problems:
    print('\n'.join(problems))
    sys.exit(1)
print('Static structure checks passed. Flutter analyze/test/build are still required.')
