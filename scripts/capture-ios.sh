#!/usr/bin/env bash
set -euo pipefail

mkdir -p artifacts
simulator_id=""
log_directory="artifacts"

cleanup() {
  local result=$?
  trap - EXIT
  if [[ -n "$simulator_id" ]]; then
    xcrun simctl spawn "$simulator_id" log show --style compact --last 2m \
      --predicate 'process == "BookCatalog"' > "$log_directory/app.log" 2>&1 || true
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

xcrun simctl list runtimes -j > artifacts/runtimes.json
xcrun simctl list devicetypes -j > artifacts/device-types.json
selection="$(python3 scripts/select-devices.py artifacts/runtimes.json artifacts/device-types.json)"
read -r runtime_id compact_type large_type <<< "$selection"
printf 'runtime=%s\ncompact=%s\nlarge=%s\n' "$runtime_id" "$compact_type" "$large_type" > artifacts/devices.txt

capture_device() {
  local label="$1"
  local device_type="$2"
  mkdir -p "artifacts/$label"
  simulator_id="$(xcrun simctl create "BookCatalog $label" "$device_type" "$runtime_id")"
  log_directory="artifacts/$label"
  printf '%s\n' "$simulator_id" > "$log_directory/simulator-id.txt"
  xcrun simctl boot "$simulator_id"
  xcrun simctl bootstatus "$simulator_id" -b
  xcrun simctl ui "$simulator_id" appearance light
  xcrun simctl status_bar "$simulator_id" override \
    --time '9:41' --dataNetwork wifi --wifiMode active --wifiBars 3 \
    --batteryState charged --batteryLevel 100
  xcrun simctl install "$simulator_id" build/Build/Products/Debug-iphonesimulator/BookCatalog.app
  xcrun simctl launch "$simulator_id" com.warp9214.bookcatalog | tee "$log_directory/launch.log"
  sleep 5
  xcrun simctl io "$simulator_id" screenshot "$log_directory/bookcatalog-iphone.png"
  test -s "$log_directory/bookcatalog-iphone.png"
  sips -g pixelWidth -g pixelHeight "$log_directory/bookcatalog-iphone.png" > "$log_directory/screen-size.txt"
  xcrun simctl spawn "$simulator_id" log show --style compact --last 2m \
    --predicate 'process == "BookCatalog"' > "$log_directory/app.log" 2>&1 || true
  xcrun simctl shutdown "$simulator_id"
  xcrun simctl delete "$simulator_id"
  simulator_id=""
}

capture_device compact "$compact_type"
capture_device large "$large_type"

xcrun lipo "build/Build/Products/Debug-iphonesimulator/BookCatalog.app/BookCatalog" -verify_arch arm64 x86_64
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
