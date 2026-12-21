#!/bin/zsh
# Records the README walkthrough (WalkthroughUITests) in the watch simulator
# and turns it into walkthrough.gif. Needs ffmpeg (brew install ffmpeg).
#
#   Tools/record_walkthrough.sh [simulator-id]
set -euo pipefail
cd "$(dirname "$0")/.."

SIM=${1:-$(xcrun simctl list devices available | grep -m1 "Apple Watch" | grep -oE '[0-9A-F-]{36}')}
WORK=$(mktemp -d)
DD="$WORK/DerivedData"
TEST=(-project OldSkool.xcodeproj -scheme "OldSkool Watch App" -destination "id=$SIM" -derivedDataPath "$DD"
      -only-testing:"OldSkool Watch AppUITests/WalkthroughUITests" -parallel-testing-enabled NO)

xcrun simctl boot "$SIM" 2>/dev/null || true
xcodebuild build-for-testing "${TEST[@]}" -quiet

xcrun simctl io "$SIM" recordVideo --codec=h264 --force "$WORK/raw.mp4" &
RECORDER=$!
sleep 2
xcodebuild test-without-building "${TEST[@]}" -quiet || { kill -INT $RECORDER; exit 1; }
sleep 1
kill -INT $RECORDER
wait $RECORDER || true

# Drop the launch: start one second before the first frame showing the rows
START=$(ffmpeg -i "$WORK/raw.mp4" -vf "blackdetect=d=0.5:pix_th=0.05" -an -f null - 2>&1 \
  | grep -oE 'black_end:[0-9.]+' | tail -1 | cut -d: -f2)
START=${START:-0}

# End three seconds after the last screen change, ignoring the test closing the app
DURATION=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$WORK/raw.mp4")
LAST=$(ffmpeg -i "$WORK/raw.mp4" -vf "select='gt(scene,0.02)',showinfo" -an -f null - 2>&1 \
  | grep -oE 'pts_time:[0-9.]+' | cut -d: -f2 | awk -v d="$DURATION" '$1 < d - 2' | tail -1)
END=$(( ${LAST:-$DURATION} + 3 ))

# Played 1.6x faster so the whole tour takes about half a minute
ffmpeg -v error -y -ss "$START" -to "$END" -i "$WORK/raw.mp4" \
  -vf "setpts=PTS/1.6,fps=15,scale=240:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=64[p];[b][p]paletteuse=dither=none" \
  walkthrough.gif
echo "walkthrough.gif: $(du -h walkthrough.gif | cut -f1), raw video in $WORK/raw.mp4"
