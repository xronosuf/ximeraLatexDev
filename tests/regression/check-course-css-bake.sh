#!/usr/bin/env bash
# Preserve the standalone no-video fixture and suite entry point.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec bash "$here/lib/cfg-bake.sh" no-video
