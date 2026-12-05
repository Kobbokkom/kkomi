#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 2 || ! "$1" =~ ^[1-9][0-9]*$ ]]; then
  echo "Usage: bash tools/build-onestore.sh BUILD_NUMBER /path/to/output.apk" >&2
  exit 2
fi

build_number=$1
output=$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).absolute())' "$2")
if [[ -e "$output" ]]; then
  echo "Output already exists: $output" >&2
  exit 2
fi

cd -- "$(dirname -- "$0")/.."
signing_properties="$PWD/android/key.properties"
if [[ ! -f "$signing_properties" ]]; then
  echo "ONE Store signing requires android/key.properties." >&2
  exit 2
fi

build_dir=$(mktemp -d "${TMPDIR:?Set TMPDIR for the isolated APK build}/kkomi-onestore.XXXXXXXX")
trap 'rm -rf -- "$build_dir"' EXIT
git ls-files -z -- android assets lib pubspec.yaml pubspec.lock tools | tar -cf - --null -T - | tar -xf - -C "$build_dir"
cp tools/onestore/ads.dart "$build_dir/lib/ads.dart"
if [[ -f android/local.properties ]]; then
  cp android/local.properties "$build_dir/android/local.properties"
fi
cd -- "$build_dir"

python3 - <<'PY'
from pathlib import Path

for filename, marker in (
    ('pubspec.yaml', '  google_mobile_ads:'),
    ('android/app/src/main/AndroidManifest.xml', 'android:name="com.google.android.gms.ads.APPLICATION_ID"'),
):
    path = Path(filename)
    lines = path.read_text(encoding='utf-8').splitlines(keepends=True)
    kept = [line for line in lines if marker not in line]
    if len(kept) != len(lines) - 1:
        raise SystemExit(f'Expected one AdMob declaration in {filename}')
    path.write_text(''.join(kept), encoding='utf-8')
PY

ORG_GRADLE_PROJECT_distribution=onestore \
ORG_GRADLE_PROJECT_uploadSigningProperties="$signing_properties" \
  flutter build apk --release --build-number="$build_number"
cp -n build/app/outputs/flutter-apk/app-release.apk "$output"
