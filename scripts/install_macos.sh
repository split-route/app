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
# The certificate CI signs releases with, by its SHA-1 (the leaf hash in scripts/designated-requirement.txt): a name can match
# several copies or another certificate, a hash only this one. The same certificate means macOS sees the installed app as the
# released one (its keychain entries, its permissions).
EXPECTED=$(cat scripts/designated-requirement.txt)
CERT=$(printf '%s' "$EXPECTED" | sed -n 's/.*certificate leaf = H"\([0-9a-fA-F]*\)".*/\1/p' | tr a-f A-F)
ID=${SIGN_IDENTITY:-$CERT}
DST=/Applications/Splitroute.app
BUNDLE_ID=io.splitroute.app
OLD_BUNDLE_ID=io.github.aliraghebi.splitroute.app # before 0.7
OLD_LABEL=io.github.aliraghebi.splitroute
TAGS=with_gvisor,with_quic,with_utls,with_wireguard,with_openvpn,with_openconnect,with_sstp,with_ikev2,with_naive_outbound,with_dhcp
VERSION=${VERSION:-$(git describe --tags --always --dirty 2>/dev/null || echo dev)}

security find-identity -p codesigning 2>/dev/null | grep -q "$ID" || { echo "error: no signing identity $ID in your keychains (import CI's .p12: the SIGNING_P12_BASE64 secret)" >&2; exit 1; }

echo "==> building the service program"
case $(uname -m) in arm64) GOARCH=arm64 ;; *) GOARCH=amd64 ;; esac
BIN=$(mktemp -d)/splitrouted
(cd "$CORE_DIR" && CGO_ENABLED=1 GOOS=darwin GOARCH=$GOARCH go build -trimpath -tags "$TAGS" -ldflags "-s -w -X main.version=$VERSION" -o "$BIN" ./cmd/splitrouted)

echo "==> building the command line"
CLI=$(dirname "$BIN")/splitroute
(cd cli && CGO_ENABLED=0 GOOS=darwin GOARCH=$GOARCH go build -trimpath -ldflags "-s -w -X main.version=$VERSION" -o "$CLI" .)

echo "==> building the app"
flutter build macos --release
APP="$APP_ROOT/build/macos/Build/Products/Release/Splitroute.app"
[ -d "$APP" ] || { echo "error: $APP was not built" >&2; exit 1; }
mkdir -p "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/Resources/splitrouted"
# Not in Resources, where the old Swift app had a program of this name, nor in MacOS, where it is the app's own but for the case.
mkdir -p "$APP/Contents/Helpers"
cp "$CLI" "$APP/Contents/Helpers/splitroute"

echo "==> signing with \"$ID\""
# Inside out: the service program and the command line, then the app (which seals it). The entitlements are the app's own.
codesign --force --sign "$ID" "$APP/Contents/Resources/splitrouted"
codesign --force --sign "$ID" "$APP/Contents/Helpers/splitroute"
codesign --force --sign "$ID" --entitlements macos/Runner/Release.entitlements "$APP"
codesign --verify --strict "$APP"
GOT=$(codesign -dr - "$APP" 2>&1 | sed -n 's/^designated => //p')
if [ "$GOT" != "$EXPECTED" ]; then
  echo "error: the designated requirement is not the release's (CI's certificate and bundle ID)" >&2
  echo "  expected: $EXPECTED" >&2
  echo "  got:      $GOT" >&2
  exit 1
fi
echo "    $GOT"
if [ -d "$DST" ]; then
  echo "    installed: $(codesign -dr - "$DST" 2>&1 | sed -n 's/^designated => //p')"
fi
[ "${DRY:-}" = 1 ] && { echo "DRY=1: built and signed $APP; nothing was replaced"; exit 0; }

echo "==> quitting the app"
# A signal, not a quit: while connected a quit asks the person. The connection stays with the service.
pkill -x Splitroute 2>/dev/null || true
osascript -e "tell application id \"$OLD_BUNDLE_ID\" to quit" >/dev/null 2>&1 || true
for _ in 1 2 3 4 5 6 7 8 9 10; do pgrep -x Splitroute >/dev/null || break; sleep 1; done
pkill -9 -x Splitroute 2>/dev/null || true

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
