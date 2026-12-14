#!/usr/bin/env bash

set -euo pipefail

log()   { printf "\033[1;34minfo    \033[0m %s\n" "$*"; }
error() { printf "\033[1;31merror   \033[0m %s\n" "$*" >&2; }

SOURCE="${1:-/storage/data/input/input_mart_mihkel}"
BIN="${HOME}/.local/bin"

for binary in uv uvx; do
    if [[ ! -f "$SOURCE/bin/$binary" ]]; then
        error "binary not found: $SOURCE/bin/$binary"
        exit 1
    fi
done

shopt -s nullglob
archives=("$SOURCE"/python/*.tar.gz)

if [[ ${#archives[@]} -eq 0 ]]; then
    error "no Python archives found in $SOURCE/python"
    exit 1
fi

if [[ -f "$SOURCE/python/SHA256SUMS" ]]; then
    (cd "$SOURCE/python" && shasum -a 256 -c SHA256SUMS)
else
    log "no SHA256SUMS found; Python archives cannot be verified"
fi

mkdir -p "$BIN"

for binary in uv uvx; do
    rm -rf -- "${BIN:?}/${binary:?}"
    install -m 755 "$SOURCE/bin/$binary" "$BIN/$binary"
done

DESTINATION="$("$BIN/uv" python dir)"
mkdir -p "$DESTINATION"
WORKDIR="$(mktemp -d "$DESTINATION/.install-python.XXXXXXXX")"
trap 'rm -rf "$WORKDIR"' EXIT

for archive in "${archives[@]}"; do
    name="$(basename "$archive" .tar.gz)"
    log "installing $name..."
    mkdir "$WORKDIR/$name"
    tar -xzf "$archive" --strip-components=1 -C "$WORKDIR/$name"
    rm -rf -- "${DESTINATION:?}/${name:?}"
    mv -- "$WORKDIR/$name" "$DESTINATION/$name"
done

log "installed uv and uvx to $BIN"
log "Python installations are in $DESTINATION"

if [[ ":${PATH:-}:" != *":$BIN:"* ]]; then
    log "add $BIN to PATH to use uv and uvx"
fi
