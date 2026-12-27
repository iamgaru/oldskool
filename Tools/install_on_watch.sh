#!/bin/zsh
# Builds the personal (Debug) app for a real Apple Watch, installs it and launches it.
# With no argument it uses the first paired watch that devicectl knows about.
#
#   Tools/install_on_watch.sh [watch-udid]
set -euo pipefail
cd "$(dirname "$0")/.."

DERIVED=${DERIVED_DATA:-build}
APP="$DERIVED/Build/Products/Debug-watchos/OldSkool Watch App.app"
BUNDLE_ID=io.gamu.OldSkool.watchkitapp

WATCH=${1:-}
if [[ -z "$WATCH" ]]; then
  LIST=$(mktemp)
  xcrun devicectl list devices -q -j "$LIST" >/dev/null
  # Real watches have hardware UDIDs like 00008310-000E246822A0E01E; simulators have UUIDs
  WATCH=$(python3 -I -c '
import json, re, sys
for d in json.load(open(sys.argv[1]))["result"]["devices"]:
    udid = d["hardwareProperties"].get("udid", "")
    if d["hardwareProperties"].get("deviceType") == "appleWatch" and re.fullmatch(r"[0-9A-F]{8}-[0-9A-F]{16}", udid):
        print(udid); break
' "$LIST")
  rm -f "$LIST"
fi
if [[ -z "$WATCH" ]]; then
  echo "No paired Apple Watch found. Pass its UDID: make install WATCH=<udid>" >&2
  exit 1
fi
echo "Watch: $WATCH"

xcodebuild -project OldSkool.xcodeproj -scheme "OldSkool Watch App" -configuration Debug \
  -destination "id=$WATCH" -derivedDataPath "$DERIVED" \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration -quiet build

# The watch is often briefly unreachable over Wi-Fi: try a few times
for attempt in 1 2 3; do
  if xcrun devicectl device install app --device "$WATCH" "$APP"; then
    xcrun devicectl device process launch --device "$WATCH" --terminate-existing "$BUNDLE_ID"
    exit 0
  fi
  echo "Install failed (attempt $attempt of 3). Keep the watch unlocked and on its charger." >&2
  sleep 10
done
exit 1
