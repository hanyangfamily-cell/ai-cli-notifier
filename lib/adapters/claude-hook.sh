#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-python3}"

STDIN_TMP="$(mktemp)"
cat > "$STDIN_TMP"

MESSAGE="$("$PYTHON_BIN" "$ROOT_DIR/lib/core/extract_summary.py" --source claude < "$STDIN_TMP" 2>/dev/null || printf 'Task completed')"
rm -f "$STDIN_TMP"

TITLE="${AI_CLI_NOTIFIER_TITLE:-${CLAUDE_NOTIFIER_TITLE:-Claude CLI}}"
SOUND="${AI_CLI_NOTIFIER_SOUND:-${CLAUDE_NOTIFIER_SOUND:-default}}"

"$ROOT_DIR/lib/platform/macos-notify.sh" "$MESSAGE" "$TITLE" "$SOUND"
