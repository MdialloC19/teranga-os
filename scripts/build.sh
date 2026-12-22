#!/bin/bash
# Compatibility entry point; all builds use the same pipeline.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
edition="${1:?Usage: $0 desktop|leger|server [version]}"
version="${2:-0.1.1-alpha}"
exec bash "$SCRIPT_DIR/build-edition.sh" --edition "$edition" --version "$version"
