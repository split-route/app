#!/bin/sh
# Regenerates lib/wire from the control API's proto in split-route/core. CORE_DIR is a checkout of it (default ../core).
set -eu
cd "$(dirname "$0")/.."
CORE_DIR=${CORE_DIR:-../core}
PROTO="$CORE_DIR/supervisor/api/proto"
export PATH="$HOME/.pub-cache/bin:$PATH"
command -v protoc-gen-dart >/dev/null || dart pub global activate protoc_plugin
rm -rf lib/wire && mkdir -p lib/wire
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cat > "$TMP/buf.gen.yaml" <<YAML
version: v2
plugins:
  - local: protoc-gen-dart
    out: $PWD/lib/wire
    opt: grpc
YAML
(cd "$PROTO" && go run github.com/bufbuild/buf/cmd/buf@v1.75.0 generate --template "$TMP/buf.gen.yaml")
