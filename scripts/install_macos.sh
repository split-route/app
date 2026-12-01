#!/bin/sh
# Builds the macOS app, signs it with the identity the Swift app was signed with ("Splitroute Signing", so the bundle ID and the
# certificate are the same and macOS treats it as the same app), then replaces /Applications/Splitroute.app and the system service:
#
#   1. builds the app and the service program (splitrouted, from a core checkout: CORE_DIR, default ../core) and signs both;
#   2. quits the running app;
#   3. stops the old service (its kill switch rules first, so the network is never left blocked) and removes it;
#   4. replaces the app in /Applications;
#   5. installs the new service (splitroute-next, root, launchd) and opens the app.
#
# DRY=1 stops after step 1 and replaces nothing. The steps that need root ask for your password once (sudo).
set -eu
cd "$(dirname "$0")/.."
APP_ROOT=$PWD
CORE_DIR=$(cd "${CORE_DIR:-../core}" && pwd)
ID=${SIGN_IDENTITY:-Splitroute Signing}
DST=/Applications/Splitroute.app
BUNDLE_ID=io.github.aliraghebi.splitroute.app
OLD_LABEL=io.github.aliraghebi.splitroute
TAGS=with_gvisor,with_quic,with_utls,with_wireguard,with_openvpn,with_openconnect
VERSION=${VERSION:-$(git describe --tags --always --dirty 2>/dev/null || echo dev)}

security find-certificate -c "$ID" >/dev/null 2>&1 || { echo "error: no \"$ID\" certificate in your keychains (scripts/make-signing-cert.sh in split-route/macos makes it, or import its .p12)" >&2; exit 1; }

echo "==> building the service program"
case $(uname -m) in arm64) GOARCH=arm64 ;; *) GOARCH=amd64 ;; esac
BIN=$(mktemp -d)/splitrouted
(cd "$CORE_DIR" && CGO_ENABLED=1 GOOS=darwin GOARCH=$GOARCH go build -trimpath -tags "$TAGS" -ldflags "-s -w -X main.version=$VERSION" -o "$BIN" ./cmd/splitrouted)

echo "==> building the app"
flutter build macos --release
APP="$APP_ROOT/build/macos/Build/Products/Release/Splitroute.app"
[ -d "$APP" ] || { echo "error: $APP was not built" >&2; exit 1; }
mkdir -p "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/Resources/splitrouted"

echo "==> signing with \"$ID\""
# Inside out: the service program, then the app (which seals it). The entitlements are the app's own.
codesign --force --sign "$ID" "$APP/Contents/Resources/splitrouted"
codesign --force --sign "$ID" --entitlements macos/Runner/Release.entitlements "$APP"
codesign --verify --strict "$APP"
echo "    $(codesign -dr - "$APP" 2>&1 | sed -n 's/^designated => //p')"
if [ -d "$DST" ]; then
  echo "    installed: $(codesign -dr - "$DST" 2>&1 | sed -n 's/^designated => //p')"
fi
[ "${DRY:-}" = 1 ] && { echo "DRY=1: built and signed $APP; nothing was replaced"; exit 0; }

echo "==> quitting the app"
osascript -e "tell application id \"$BUNDLE_ID\" to quit" >/dev/null 2>&1 || true
for _ in 1 2 3 4 5 6 7 8 9 10; do pgrep -x Splitroute >/dev/null || break; sleep 1; done
pkill -x Splitroute 2>/dev/null || true

echo "==> stopping the old service"
# The old kill switch rules first (its program is in the app that is about to go), then the service itself.
if [ -x "$DST/Contents/Resources/splitroute" ]; then
  sudo "$DST/Contents/Resources/splitroute" killswitch off || true
fi
sudo launchctl bootout "system/$OLD_LABEL" 2>/dev/null || true
sudo rm -f "/Library/LaunchDaemons/$OLD_LABEL.plist"

echo "==> replacing $DST"
rm -rf "$DST" 2>/dev/null || sudo rm -rf "$DST"
ditto "$APP" "$DST" 2>/dev/null || sudo ditto "$APP" "$DST"

echo "==> installing the new service"
sudo "$DST/Contents/Resources/splitrouted" install

echo "==> opening the app"
open "$DST"
