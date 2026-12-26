#!/usr/bin/env bash
# Packs an app bundle into a styled DMG: the app and an Applications link side by side on a drawn background (dmg/background.swift),
# laid out by Finder itself, with the app's icon as the volume icon. Needs a logged-in Mac (Finder lays the window out); in CI the macOS
# runners have one. Without Finder (or if it refuses), the DMG is still made, with the default layout.
#
#   ./scripts/make_dmg.sh [path/to/Splitroute.app] [out.dmg]
#
# With no app given, it takes the newest of the release and debug builds; with no output, dist/Splitroute.dmg.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"
PRODUCTS="$ROOT/build/macos/Build/Products"
APP="${1:-$(ls -dt "$PRODUCTS/Release/Splitroute.app" "$PRODUCTS/Debug/Splitroute.app" 2>/dev/null | head -1)}"
OUT="${2:-$ROOT/dist/Splitroute.dmg}"
VOL="Splitroute"
[ -n "$APP" ] && [ -d "$APP" ] || { echo "no app to pack: build one first (flutter build macos), or pass its path" >&2; exit 1; }
echo "==> packing $APP"

WORK="$(mktemp -d)"
MOUNT=""
cleanup() {
  [ -n "$MOUNT" ] && hdiutil detach -quiet -force "$MOUNT" 2>/dev/null || true
  rm -rf "$WORK"
}
trap cleanup EXIT

# hdiutil fails now and then on a busy machine ("Resource busy"), and works a moment later.
retry() {
  local n=1
  until "$@"; do
    [ "$n" -lt 5 ] || { echo "error: failed $n times: $*" >&2; return 1; }
    echo "failed, trying again ($n): $*" >&2
    n=$((n + 1))
    sleep 5
  done
}

# Ejects the image by its device, which is there until all of it is gone. An eject can report a failure and be done all the same: then
# there is nothing left to eject, and that is no failure.
attached() { grep -qE "^$DEVICE[[:space:]]" <<<"$(hdiutil info)"; }
eject() { hdiutil detach -force "$DEVICE" || ! attached; }

echo "==> background"
swift "$HERE/dmg/background.swift" "$WORK"
mkdir -p "$WORK/stage/.background"
# One TIFF with both resolutions: Finder shows the sharp one on a Retina screen.
tiffutil -cathidpicheck "$WORK/background.png" "$WORK/background@2x.png" -out "$WORK/stage/.background/background.tiff" >/dev/null

echo "==> staging"
ditto "$APP" "$WORK/stage/Splitroute.app"
ln -s /Applications "$WORK/stage/Applications"

# A writable image a little bigger than its content, so Finder can write its layout (.DS_Store) into it.
SIZE_MB=$(( $(du -sm "$WORK/stage" | cut -f1) + 20 ))
retry hdiutil create -ov -volname "$VOL" -srcfolder "$WORK/stage" -fs HFS+ -format UDRW -size "${SIZE_MB}m" "$WORK/rw.dmg"
# A volume of the same name already mounted (a DMG opened earlier) would make this one "Split Route 1": the script would lay out the wrong one.
if [ -d "/Volumes/$VOL" ]; then hdiutil detach -quiet -force "/Volumes/$VOL" || true; fi
ATTACHED="$(hdiutil attach -readwrite -noverify -noautoopen "$WORK/rw.dmg")"
DEVICE="$(awk '/^\/dev\//{print $1; exit}' <<<"$ATTACHED")"
MOUNT="$(awk -F'\t' '/\/Volumes\//{print $NF}' <<<"$ATTACHED")"

# The app's icon as the volume's (copied onto the mounted volume: hdiutil leaves it out of -srcfolder). Finder's layout pass below
# deletes the file, so it is copied before (for Finder to save its place, off the window) and again after.
ICNS="$APP/Contents/Resources/AppIcon.icns"
volume_icon() {
  [ -f "$ICNS" ] || return 0
  cp "$ICNS" "$MOUNT/.VolumeIcon.icns"
  SetFile -a C "$MOUNT" || echo "warning: could not set the volume icon" >&2
}
volume_icon

echo "==> layout"
# Must match dmg/background.swift: a 660x420 window, 128 pt icons centered at (170, 200) and (490, 200).
if ! osascript <<APPLESCRIPT
tell application "Finder"
  tell disk "$(basename "$MOUNT")"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set pathbar visible of container window to false -- it covers the bottom of the background
    set the bounds of container window to {200, 120, 860, 568}
    set opts to the icon view options of container window
    set arrangement of opts to not arranged
    set icon size of opts to 128
    set text size of opts to 13
    set background picture of opts to file ".background:background.tiff"
    set position of item "Splitroute.app" of container window to {170, 200}
    set position of item "Applications" of container window to {490, 200}
    -- Below the window, for a Finder that shows hidden files.
    repeat with dotName in {".background", ".fseventsd", ".VolumeIcon.icns", ".Trashes", ".DS_Store"}
      try
        set position of item dotName of container window to {170, 900}
      end try
    end repeat
    close
    open
    update without registering applications
    delay 1
    close
  end tell
end tell
APPLESCRIPT
then
  echo "warning: Finder did not lay the window out (allow Terminal to control Finder in System Settings > Privacy > Automation); the DMG has the default layout" >&2
fi


volume_icon
chmod -Rf go-w "$MOUNT" 2>/dev/null || true
sync
hdiutil detach -quiet "$DEVICE" || retry eject
MOUNT=""

echo "==> compressing"
mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"
retry hdiutil convert "$WORK/rw.dmg" -ov -format ULMO -o "$OUT"
echo "$OUT"
