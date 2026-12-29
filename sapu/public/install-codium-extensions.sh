#!/usr/bin/env bash

set -euo pipefail

log()   { printf "\033[1;34minfo    \033[0m %s\n" "$*"; }
error() { printf "\033[1;31merror   \033[0m %s\n" "$*" >&2; }

SOURCE="${1:-/storage/data/input/input_mart_mihkel}"
ARCHIVE="${SOURCE}/vendor/codium-extensions.tar.gz"

if [[ ! -f "$ARCHIVE" ]]; then
    error "Codium extensions archive not found: $ARCHIVE"
    exit 1
fi

if ! command -v codium > /dev/null 2>&1; then
    error "codium command not found"
    exit 1
fi

WORKDIR="$(mktemp -d)"
trap 'rm -rf "${WORKDIR}"' EXIT

log "unpacking Codium extensions..."
tar -xzf "$ARCHIVE" -C "$WORKDIR"

MANIFEST="${WORKDIR}/extensions.list"

if [[ ! -f "$MANIFEST" ]]; then
    error "Codium extensions archive is missing extensions.list"
    exit 1
fi

found=0

while IFS= read -r filename; do
    if [[ -z "$filename" ]]; then
        continue
    fi

    extension="${WORKDIR}/${filename}"

    if [[ ! -f "$extension" ]]; then
        error "Codium extension archive is missing $filename"
        exit 1
    fi

    log "installing $filename..."
    codium --install-extension "$extension" --force
    found=$((found + 1))
done < "$MANIFEST"

if [[ "$found" -eq 0 ]]; then
    error "no Codium extensions found in $ARCHIVE"
    exit 1
fi

log "Codium extensions installed"
