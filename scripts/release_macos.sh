#!/bin/sh
# Builds the release: the macOS app (universal) with the service program inside, signed with "Splitroute Signing" (the identity the
# Swift app was signed with: macOS then treats this as the same app), checked against scripts/designated-requirement.txt, and packaged
# in dist/ with .sha256 files: Splitroute_<version>_macos_apple_silicon and _macos_intel (.dmg and .zip), and _macos.zip for both.
#
#   VERSION=0.1.0 ./scripts/release_macos.sh
#
# CORE_DIR is a checkout of split-route/core (default ../core). SIGN_IDENTITY names another identity (CI imports the certificate from
# its secrets into a keychain on the search list). REQUIRE_SIGNING_CERT=1 (CI) refuses to run without the identity instead of
# signing ad hoc, which would change the app's identity.
set -eu
cd "$(dirname "$0")/.."
ROOT=$PWD
CORE_DIR=$(cd "${CORE_DIR:-../core}" && pwd)
VERSION=${VERSION:?set VERSION, e.g. 0.1.0}
BUILD_NUMBER=${BUILD_NUMBER:-1}
ID=${SIGN_IDENTITY:-Splitroute Signing}
TAGS=with_gvisor,with_quic,with_utls,with_wireguard,with_openvpn,with_openconnect,with_sstp,with_ikev2,with_naive_outbound,with_dhcp
EXPECTED=$(cat scripts/designated-requirement.txt)
DIST="$ROOT/dist"
APP="$ROOT/build/macos/Build/Products/Release/Splitroute.app"

if ! security find-identity -p codesigning 2>/dev/null | grep -q "\"$ID\""; then
  [ "${REQUIRE_SIGNING_CERT:-}" = 1 ] && { echo "error: no \"$ID\" signing identity in the keychains" >&2; exit 1; }
  echo "warning: no \"$ID\" identity: signing ad hoc (the app will not be the same app to macOS)" >&2
  ID=-
fi

rm -rf "$DIST" && mkdir -p "$DIST"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# The oldest macOS the app runs on (the Xcode project's MACOSX_DEPLOYMENT_TARGET). cgo builds take it from here; without it they
# take the build machine's SDK version, and the service would not start on an older macOS.
MIN_MACOS=14.0
export MACOSX_DEPLOYMENT_TARGET=$MIN_MACOS

echo "==> the service program, both architectures"
# GOWORK=off: the core builds from its own go.mod, as it does for its users.
for arch in arm64 amd64; do
  (cd "$CORE_DIR" && GOWORK=off CGO_ENABLED=1 GOOS=darwin GOARCH=$arch go build -trimpath -tags "$TAGS" -ldflags "-s -w -X main.version=$VERSION" -o "$WORK/splitrouted-$arch" ./cmd/splitrouted)
done
lipo -create -output "$WORK/splitrouted" "$WORK/splitrouted-arm64" "$WORK/splitrouted-amd64"

echo "==> the command line, both architectures"
for arch in arm64 amd64; do
  (cd "$ROOT/cli" && GOWORK=off CGO_ENABLED=0 GOOS=darwin GOARCH=$arch go build -trimpath -ldflags "-s -w -X main.version=$VERSION" -o "$WORK/splitroute-$arch" .)
done
lipo -create -output "$WORK/splitroute" "$WORK/splitroute-arm64" "$WORK/splitroute-amd64"

echo "==> the app"
# The sqlite3 package downloads its prebuilt library for both architectures at build time; that download fails now and then.
n=0
until flutter build macos --release --build-name "$VERSION" --build-number "$BUILD_NUMBER" --dart-define="APP_VERSION=$VERSION"; do
  n=$((n + 1))
  [ "$n" -ge 3 ] && { echo "error: the app did not build" >&2; exit 1; }
  echo "build failed, trying again ($n)" >&2
  sleep 20
done
[ -d "$APP" ] || { echo "error: $APP was not built" >&2; exit 1; }
mkdir -p "$APP/Contents/Resources"
cp "$WORK/splitrouted" "$APP/Contents/Resources/splitrouted"
# Not in Resources, where the old Swift app had a program of this name, nor in MacOS, where it is the app's own but for the case.
mkdir -p "$APP/Contents/Helpers"
cp "$WORK/splitroute" "$APP/Contents/Helpers/splitroute"

# seal <app>: signs it inside out: the service program and the command line, then the app (which seals it). The entitlements are the app's own.
seal() {
  codesign --force --sign "$ID" "$1/Contents/Resources/splitrouted"
  codesign --force --sign "$ID" "$1/Contents/Helpers/splitroute"
  codesign --force --sign "$ID" --entitlements macos/Runner/Release.entitlements "$1"
  codesign --verify --deep --strict "$1"
  # "The same signature" is this: the same designated requirement as the app that is installed now. Anything else is a different app.
  GOT=$(codesign -dr - "$1" 2>&1 | sed -n 's/^designated => //p')
  if [ "$ID" != - ] && [ "$GOT" != "$EXPECTED" ]; then
    echo "error: the designated requirement is not the expected one" >&2
    echo "  expected: $EXPECTED" >&2
    echo "  got:      $GOT" >&2
    exit 1
  fi
}

echo "==> signing with \"$ID\""
seal "$APP"
echo "    $GOT"
echo "    app: $(lipo -archs "$APP/Contents/MacOS/Splitroute"), service: $(lipo -archs "$APP/Contents/Resources/splitrouted")"

echo "==> every binary runs on Intel and Apple silicon, from macOS $MIN_MACOS"
bad=0
find "$APP" -type f > "$WORK/binaries" # every file: some frameworks' binaries are not marked executable
while IFS= read -r f; do
  archs=$(lipo -archs "$f" 2>/dev/null) || continue # not a Mach-O file
  for a in x86_64 arm64; do
    case " $archs " in *" $a "*) ;; *) echo "error: ${f#"$APP"/} has no $a ($archs)" >&2; bad=1; continue ;; esac
    minos=$(vtool -arch "$a" -show-build "$f" 2>/dev/null | awk '$1 == "minos" { print $2; exit }')
    if [ -n "$minos" ] && [ "$(printf '%s\n%s\n' "$minos" "$MIN_MACOS" | sort -V | tail -1)" != "$MIN_MACOS" ]; then
      echo "error: ${f#"$APP"/} ($a) needs macOS $minos" >&2
      bad=1
    fi
  done
done < "$WORK/binaries"
[ "$bad" = 0 ] || exit 1

echo "==> packaging"
NAME="Splitroute_${VERSION}_macos"
# For both kinds of Mac: the zip only. The app's updater takes it up to version 0.14, which knows no other name: keep it until those
# are gone.
ditto -c -k --keepParent "$APP" "$DIST/$NAME.zip"
# One kind each, about half the size: the DMG to install from, the zip for the updater (lib/domain/updates.dart has the names).
for kind in arm64:apple_silicon x86_64:intel; do
  arch=${kind%%:*} name="${NAME}_${kind#*:}"
  thin="$WORK/$arch/Splitroute.app"
  mkdir -p "$WORK/$arch"
  ditto "$APP" "$thin"
  while IFS= read -r f; do
    bin="$thin/${f#"$APP"/}"
    archs=$(lipo -archs "$bin" 2>/dev/null) || continue
    # lipo, not ditto --arch: that left the app's own binary whole on the CI's Mac. Written into the same file, which keeps its mode.
    if [ "$archs" != "$arch" ]; then
      lipo "$bin" -thin "$arch" -output "$WORK/slice"
      cat "$WORK/slice" > "$bin"
      archs=$(lipo -archs "$bin")
    fi
    [ "$archs" = "$arch" ] || { echo "error: ${f#"$APP"/} is $archs in the $arch app" >&2; exit 1; }
  done < "$WORK/binaries"
  seal "$thin"
  ditto -c -k --keepParent "$thin" "$DIST/$name.zip"
  "$ROOT/scripts/make_dmg.sh" "$thin" "$DIST/$name.dmg"
done
(cd "$DIST" && for f in *.zip *.dmg; do shasum -a 256 "$f" > "$f.sha256"; done)
ls -la "$DIST"
