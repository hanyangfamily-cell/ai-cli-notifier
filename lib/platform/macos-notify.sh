#!/bin/bash

set -euo pipefail

MESSAGE="${1:-}"
TITLE="${2:-AI CLI Notifier}"
SOUND="${3:-default}"

if [ -z "$MESSAGE" ]; then
  exit 0
fi

if command -v terminal-notifier >/dev/null 2>&1; then
  NOTIFIER="$(command -v terminal-notifier)"
elif [ -x /opt/homebrew/bin/terminal-notifier ]; then
  NOTIFIER="/opt/homebrew/bin/terminal-notifier"
elif [ -x /usr/local/bin/terminal-notifier ]; then
  NOTIFIER="/usr/local/bin/terminal-notifier"
else
  exit 0
fi

"$NOTIFIER" -title "$TITLE" -message "$MESSAGE" -sound "$SOUND" >/dev/null 2>&1 || true
