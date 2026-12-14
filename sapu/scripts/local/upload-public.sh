#!/usr/bin/env bash

set -euo pipefail

log()   { printf "\033[1;34minfo    \033[0m %s\n" "$*"; }
error() { printf "\033[1;31merror   \033[0m %s\n" "$*" >&2; }

ALIAS="${1:?MinIO alias is required}"
PREFIX="${2:?MinIO prefix is required}"
TARGET="${ALIAS}/${PREFIX%/}/public/"

shopt -s nullglob
scripts=(public/*.sh)

if [[ ${#scripts[@]} -eq 0 ]]; then
    error "no public scripts found"
    exit 1
fi

for script in "${scripts[@]}"; do
    log "uploading $(basename "$script") to $TARGET..."
    mc cp "$script" "$TARGET"
done
