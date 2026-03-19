#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-python3}"

if [ "$#" -gt 0 ]; then
  PAYLOAD="$1"
else
  PAYLOAD="$(cat)"
fi

MESSAGE="$(printf '%s' "$PAYLOAD" | "$PYTHON_BIN" "$ROOT_DIR/lib/core/extract_summary.py" --source codex 2>/dev/null || printf 'Task completed')"

TITLE="${AI_CLI_NOTIFIER_TITLE:-${CODEX_NOTIFIER_TITLE:-Codex CLI}}"
SOUND="${AI_CLI_NOTIFIER_SOUND:-${CODEX_NOTIFIER_SOUND:-default}}"

"$ROOT_DIR/lib/platform/macos-notify.sh" "$MESSAGE" "$TITLE" "$SOUND"
