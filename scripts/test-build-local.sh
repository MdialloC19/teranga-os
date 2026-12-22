#!/bin/bash
# Validate the actual generated build configuration, without root or packages.
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"
exec python3 -m unittest discover -s tests -v
