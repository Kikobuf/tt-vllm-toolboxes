#!/usr/bin/env bash
#
# list-presets.sh — print the known model/device preset table from
# docs/model-presets.md so it's queryable from inside a running toolbox
# without leaving the terminal.

set -euo pipefail

PRESETS_FILE="$(dirname "$0")/../docs/model-presets.md"

if [[ ! -f "$PRESETS_FILE" ]]; then
  echo "model-presets.md not found at expected path: $PRESETS_FILE" >&2
  echo "Check the upstream list instead: https://github.com/tenstorrent/tt-inference-server/tree/main/docs/model_support" >&2
  exit 1
fi

echo "Known model / device presets (see docs/model-presets.md for full notes):"
echo ""
grep -E '^\| `' "$PRESETS_FILE" || cat "$PRESETS_FILE"
