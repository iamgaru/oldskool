#!/bin/zsh
# Takes the App Store screenshots (ScreenshotUITests) in the watch simulator,
# with sample data and without the personal-build Always on switch.
# Writes them to screenshots/.
#
#   Tools/take_screenshots.sh [simulator-id]
set -euo pipefail
cd "$(dirname "$0")/.."

SIM=${1:-$(xcrun simctl list devices available | grep -m1 "Apple Watch Series 11 (46mm)" | grep -oE '[0-9A-F-]{36}')}
OUT="$PWD/screenshots"
WORK=$(mktemp -d)
mkdir -p "$OUT"

xcrun simctl boot "$SIM" 2>/dev/null || true
# DEBUG keeps the sample data; leaving out PERSONAL_BUILD hides the Always on switch
TEST_RUNNER_SCREENSHOT_DIR="$OUT" xcodebuild test -project OldSkool.xcodeproj -scheme "OldSkool Watch App" \
  -destination "id=$SIM" -derivedDataPath "$WORK/DerivedData" -parallel-testing-enabled NO \
  -only-testing:"OldSkool Watch AppUITests/ScreenshotUITests" \
  SWIFT_ACTIVE_COMPILATION_CONDITIONS=DEBUG -quiet

sips -g pixelWidth -g pixelHeight "$OUT"/*.png | paste - - - | awk '{print $1, $3 "x" $5}'
