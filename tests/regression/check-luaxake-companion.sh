#!/usr/bin/env bash
# Same actual LuaXake implementation; run only the independent PDF companion case.
set -euo pipefail
exec bash "$(dirname "$0")/check-luaxake-targets.sh" --case companion
