#!/bin/sh
# Builds the macOS app with the service program inside it (Contents/Resources/splitrouted: the app installs it with
# `splitrouted install`, which copies it to a root-owned place). CORE_DIR is a checkout of split-route/core (default ../core).
# Not run in CI yet; signing and notarization are the release's job.
set -eu
cd "$(dirname "$0")/.."
CORE_DIR=$(cd "${CORE_DIR:-../core}" && pwd)
VERSION=${VERSION:-dev}
TAGS=with_gvisor,with_quic,with_utls,with_wireguard,with_openvpn,with_openconnect

flutter build macos --release
APP="$PWD/build/macos/Build/Products/Release/splitroute.app"
OUT=$(mktemp -d)
trap 'rm -rf "$OUT"' EXIT
for arch in arm64 amd64; do
  (cd "$CORE_DIR" && CGO_ENABLED=1 GOOS=darwin GOARCH=$arch go build -trimpath -tags "$TAGS" -ldflags "-s -w -X main.version=$VERSION" -o "$OUT/splitrouted-$arch" ./cmd/splitrouted)
done
mkdir -p "$APP/Contents/Resources"
lipo -create -output "$APP/Contents/Resources/splitrouted" "$OUT/splitrouted-arm64" "$OUT/splitrouted-amd64"
# The bundle's signature covers its files: sign again after adding one.
codesign --force --deep --sign "${SIGN_IDENTITY:--}" "$APP"
echo "$APP"
