#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Keep Linux build files and downloaded packages outside macOS shared folders.
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EDITION=desktop
VERSION=0.1.1-alpha
REFRESH=false
IMAGE=terangaos-builder:bookworm
VOLUME=terangaos-build-bookworm-amd64
fail() { echo "[ERROR] $*" >&2; exit 1; }
usage() {
    echo "Usage: $0 [--edition desktop|leger|server] [--version VERSION] [--refresh-builder]"
}
while [[ $# -gt 0 ]]; do
    case "$1" in
        --edition|--version)
            [[ $# -ge 2 && -n "$2" ]] || fail "Missing value for $1"
            case "$1" in
                --edition) EDITION="$2" ;;
                --version) VERSION="$2" ;;
            esac
            shift 2 ;;
        --refresh-builder) REFRESH=true; shift ;;
        --help|-h) usage; exit 0 ;;
        *) fail "Unknown argument: $1" ;;
    esac
done
case "$EDITION" in desktop|leger|server) ;; *) fail "Unsupported amd64 edition: $EDITION" ;; esac
[[ "$VERSION" =~ ^[0-9][A-Za-z0-9.+~-]*$ ]] || fail "Invalid version"
[[ "$PROJECT_ROOT" != *,* ]] || fail "Use a repository path without commas (Docker mount syntax)"
command -v docker >/dev/null || fail "Install Docker Desktop or Docker Engine first"
docker info >/dev/null 2>&1 || fail "Docker is unavailable. Start Docker Desktop or Docker Engine."
if [[ "$REFRESH" == true ]] || ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
    options=(--pull --platform linux/amd64 --tag "$IMAGE")
    if [[ "$REFRESH" == true ]]; then
        options+=(--no-cache)
    fi
    # This small context contains only the Dockerfile, never the source or build cache.
    docker build "${options[@]}" "$PROJECT_ROOT/build-env"
fi
docker volume create "$VOLUME" >/dev/null
mkdir -p "$PROJECT_ROOT/build"
echo "[TerangaOS] Persistent build cache: $VOLUME"
docker run --rm --privileged --platform linux/amd64 \
    --mount "type=bind,src=$PROJECT_ROOT,dst=/work,readonly" \
    --mount "type=bind,src=$PROJECT_ROOT/build,dst=/output" \
    --mount "type=volume,src=$VOLUME,dst=/var/tmp/teranga-build" \
    --workdir /work "$IMAGE" --edition "$EDITION" --version "$VERSION" \
    --build-root /var/tmp/teranga-build --output-dir /output/output
