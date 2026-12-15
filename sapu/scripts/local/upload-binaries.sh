#!/usr/bin/env bash

set -euo pipefail

log()   { printf "\033[1;34minfo    \033[0m %s\n" "$*"; }
error() { printf "\033[1;31merror   \033[0m %s\n" "$*" >&2; }

ALIAS="${1:?MinIO alias is required}"
PREFIX="${2:?MinIO prefix is required}"
TARGET="${ALIAS}/${PREFIX%/}/bin/"
BINARIES=(uv uvx bat fd fzf eza just direnv)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMUX_SESSION="${SCRIPT_DIR}/../../../bin/tmux-session"

if [[ ! -f "$TMUX_SESSION" ]]; then
    error "missing $TMUX_SESSION"
    exit 1
fi

for binary in "${BINARIES[@]}"; do
    if [[ ! -f "build/bin/$binary" ]]; then
        error "missing build/bin/$binary; run just fetch-bin first"
        exit 1
    fi
done

for binary in "${BINARIES[@]}"; do
    log "uploading $binary to $TARGET..."
    mc cp "build/bin/$binary" "$TARGET"
done

log "uploading tmux-session to $TARGET..."
mc cp "$TMUX_SESSION" "$TARGET"
