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

ditto -c -k --keepParent \
  build/Build/Products/Debug-iphonesimulator/BookCatalog.app \
  artifacts/BookCatalog-simulator.zip
unzip -t artifacts/BookCatalog-simulator.zip
