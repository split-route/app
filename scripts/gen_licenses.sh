#!/bin/sh
# Writes assets/licenses/core.txt: the licenses of everything linked into the core on macOS and Android. Run it when the core's go.mod
# changes.
set -eu
cd "$(dirname "$0")/.."
OUT="$PWD/assets/licenses/core.txt"
CHROMIUM="$PWD/scripts/chromium_license.txt"
LINE=$(printf '%080d' 0 | tr 0 -)
cd "${CORE_DIR:-../core}"
TAGS=with_gvisor,with_quic,with_utls,with_wireguard,with_openvpn,with_openconnect,with_sstp,with_ikev2,with_naive_outbound,with_dhcp
FORMAT='{{with .Module}}{{if not .Main}}{{.Path}} {{.Dir}}{{end}}{{end}}'
MODS=$(mktemp)
TMP=$(mktemp)
trap 'rm -f "$MODS" "$MODS.all" "$TMP"' EXIT
GOOS=darwin GOWORK=off go list -tags "$TAGS" -deps -f "$FORMAT" ./cmd/splitrouted > "$MODS.all"
# cgo: the NaiveProxy library is one (nothing is compiled here).
CGO_ENABLED=1 GOOS=android GOARCH=arm64 GOWORK=off go list -tags "$TAGS" -deps -f "$FORMAT" ./platform/mobile >> "$MODS.all"
sort -u "$MODS.all" | sed '/^$/d' > "$MODS"
printf 'Go\n\n' > "$TMP"
ROOT=$(go env GOROOT)
[ -f "$ROOT/LICENSE" ] || ROOT="$ROOT/.." # Homebrew keeps it one up
cat "$ROOT/LICENSE" >> "$TMP"
while read -r path dir; do
  files=$(find "$dir" -maxdepth 1 -type f \( -iname 'licen*' -o -iname 'copying*' -o -iname 'notice*' \) | sort)
  [ -n "$files" ] || { echo "no license in $path" >&2; exit 1; }
  printf '\n%s\n%s\n\n' "$LINE" "$path" >> "$TMP"
  echo "$files" | while read -r f; do cat "$f"; echo; done >> "$TMP"
done < "$MODS"
# Cronet, inside cronet-go's prebuilt libraries: Chromium's own license is not in the Go module.
{ printf '\n%s\n%s\n\n' "$LINE" 'Chromium (Cronet)'; cat "$CHROMIUM"; } >> "$TMP"
cat "$TMP" > "$OUT"
echo "$(wc -l < "$MODS" | tr -d ' ') libraries"
