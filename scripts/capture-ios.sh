#!/usr/bin/env bash
set -euo pipefail

mkdir -p artifacts
simulator_id=""

cleanup() {
  local result=$?
  trap - EXIT
  if [[ -n "$simulator_id" ]]; then
    xcrun simctl spawn "$simulator_id" log show --style compact --last 2m \
      --predicate 'process == "BookCatalog"' > artifacts/app.log 2>&1 || true
    xcrun simctl shutdown "$simulator_id" || true
    xcrun simctl delete "$simulator_id" || true
  fi
  return "$result"
}
trap cleanup EXIT

xcodebuild \
  -project iOS/BookCatalog.xcodeproj \
  -scheme BookCatalog \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build \
  ARCHS='arm64 x86_64' ONLY_ACTIVE_ARCH=NO \
  CODE_SIGNING_ALLOWED=NO \
  build 2>&1 | tee artifacts/xcodebuild.log

simulator_id="$(xcrun simctl create 'BookCatalog CI' \
  com.apple.CoreSimulator.SimDeviceType.iPhone-16 \
  com.apple.CoreSimulator.SimRuntime.iOS-18-5)"
printf '%s\n' "$simulator_id" > artifacts/simulator-id.txt
xcrun simctl boot "$simulator_id"
xcrun simctl bootstatus "$simulator_id" -b
xcrun simctl ui "$simulator_id" appearance light
xcrun simctl status_bar "$simulator_id" override \
  --time '9:41' --dataNetwork wifi --wifiMode active --wifiBars 3 \
  --batteryState charged --batteryLevel 100

xcrun simctl install "$simulator_id" build/Build/Products/Debug-iphonesimulator/BookCatalog.app
xcrun simctl launch "$simulator_id" com.warp9214.bookcatalog | tee artifacts/launch.log
sleep 5
xcrun simctl io "$simulator_id" screenshot artifacts/bookcatalog-iphone.png
test -s artifacts/bookcatalog-iphone.png

xcrun lipo -verify_arch arm64 x86_64 build/Build/Products/Debug-iphonesimulator/BookCatalog.app/BookCatalog
xcrun lipo -info build/Build/Products/Debug-iphonesimulator/BookCatalog.app/BookCatalog > artifacts/architectures.txt

ditto -c -k --keepParent \
  build/Build/Products/Debug-iphonesimulator/BookCatalog.app \
  artifacts/BookCatalog-simulator.zip
unzip -t artifacts/BookCatalog-simulator.zip
python3 - <<'PY'
import json
from pathlib import Path
import plistlib
import zipfile

archive_path = Path('artifacts/BookCatalog-simulator.zip')
with zipfile.ZipFile(archive_path) as archive:
    assert archive.testzip() is None, 'Corrupted simulator archive'
    info = plistlib.loads(archive.read('BookCatalog.app/Info.plist'))
assert info['CFBundleIdentifier'] == 'com.warp9214.bookcatalog'
assert 'iPhoneSimulator' in info.get('CFBundleSupportedPlatforms', [])
Path('artifacts/bundle-info.json').write_text(json.dumps({
    'bundleIdentifier': info['CFBundleIdentifier'],
    'version': info['CFBundleShortVersionString'],
    'build': info['CFBundleVersion'],
    'platforms': info['CFBundleSupportedPlatforms'],
}, indent=2) + '\n')
PY
