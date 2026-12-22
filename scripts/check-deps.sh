#!/bin/bash
set -euo pipefail
missing=0
for command in lb debootstrap xorriso mcopy jq cc python3 make sha256sum flock; do
    if command -v "$command" >/dev/null; then
        printf 'OK: %s\n' "$command"
    else
        printf 'Missing: %s (see docs/INSTALLATION.md)\n' "$command" >&2
        missing=$((missing + 1))
    fi
done
[[ $missing -eq 0 ]]
