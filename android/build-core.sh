#!/bin/sh
# CORE_DIR is where the core is checked out (default: next to this repository). Builds the Go core into app/libs/splitroute-core.aar (arm64 for phones, amd64 for emulators). An APK for an ABI that is not in it still installs but the core cannot load there:
# build phone APKs with `flutter build apk --target-platform android-arm64`. Needs the sagernet gomobile fork on PATH:
#   go install github.com/sagernet/gomobile/cmd/gomobile@v0.1.12 github.com/sagernet/gomobile/cmd/gobind@v0.1.12
set -e
here=$(cd "$(dirname "$0")" && pwd)
export PATH="$HOME/go/bin:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
export ANDROID_NDK_HOME="${ANDROID_NDK_HOME:-$(ls -d "$ANDROID_HOME"/ndk/* | tail -1)}"
mkdir -p "$here/app/libs" # the .aar is gitignored, so a fresh checkout has no such folder
cd "${CORE_DIR:-$here/../../core}"
# Packed relocations: 8.5 MB of tables become 1.6 (Android reads them from API 23). The symbols go here too: Gradle strips them only
# where it finds the NDK.
gomobile bind -trimpath -ldflags "-s -w -extldflags=-Wl,--pack-dyn-relocs=android" -o "$here/app/libs/splitroute-core.aar" -target "${TARGET:-android/arm64,android/amd64}" -androidapi 24 \
  -javapkg=app.splitroute -libname=splitroutecore -tags with_gvisor,with_quic,with_utls,with_wireguard,with_openvpn,with_openconnect,with_sstp,with_ikev2,with_naive_outbound,with_dhcp ./platform/mobile
rm -f "$here/app/libs/splitroute-core-sources.jar"
