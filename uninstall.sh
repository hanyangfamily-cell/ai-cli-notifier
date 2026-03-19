#!/bin/bash

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}[✓]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }

BUNDLE_DIR="$HOME/.ai-cli-notifier"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HELPER_DIR="$BUNDLE_DIR"
if [ ! -d "$HELPER_DIR/lib" ] && [ -d "$SCRIPT_DIR/lib" ]; then
  HELPER_DIR="$SCRIPT_DIR"
fi

CLAUDE_DIR="$HOME/.claude"
CLAUDE_WRAPPER="$CLAUDE_DIR/hooks/ai-cli-notifier.sh"
CLAUDE_SETTINGS="$CLAUDE_DIR/settings.json"
CODEX_DIR="$HOME/.codex"
CODEX_WRAPPER="$CODEX_DIR/ai-cli-notifier.sh"
CODEX_CONFIG="$CODEX_DIR/config.toml"

TARGET="all"

print_usage() {
  cat <<EOF
ai-cli-notifier uninstaller

Usage:
  bash uninstall.sh [--target claude|codex|all]

Options:
  --target   Uninstall from a specific CLI target (default: all)
  --help     Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target)
      shift
      [ "$#" -gt 0 ] || error "Missing value for --target"
      TARGET="$1"
      ;;
    --target=*)
      TARGET="${1#*=}"
      ;;
    --help|-h)
      print_usage
      exit 0
      ;;
    *)
      error "Unknown argument: $1"
      ;;
  esac
  shift
done

case "$TARGET" in
  claude|codex|all) ;;
  *) error "Invalid --target value: $TARGET" ;;
esac

remove_claude() {
  if [ -f "$CLAUDE_WRAPPER" ]; then
    rm "$CLAUDE_WRAPPER"
    info "Removed Claude wrapper"
  fi

  if [ -f "$CLAUDE_SETTINGS" ]; then
    python3 - "$CLAUDE_SETTINGS" "$CLAUDE_WRAPPER" "$HELPER_DIR" <<'PY'
import json
import os
import sys

settings_path, hook_path, bundle_dir = sys.argv[1], sys.argv[2], sys.argv[3]
sys.path.insert(0, os.path.join(bundle_dir, "lib"))

from install.claude_settings import remove_stop_hook

with open(settings_path, "r", encoding="utf-8") as f:
    data = json.load(f)

updated = remove_stop_hook(data, hook_path)

with open(settings_path, "w", encoding="utf-8") as f:
    json.dump(updated, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY
    info "Removed Claude hook from settings"
  fi
}

remove_codex() {
  if [ -f "$CODEX_WRAPPER" ]; then
    rm "$CODEX_WRAPPER"
    info "Removed Codex wrapper"
  fi

  if [ -f "$CODEX_CONFIG" ]; then
    python3 - "$CODEX_CONFIG" "$HELPER_DIR" <<'PY'
import os
import sys

config_path, bundle_dir = sys.argv[1], sys.argv[2]
sys.path.insert(0, os.path.join(bundle_dir, "lib"))

from install.codex_config import remove_notify_block

with open(config_path, "r", encoding="utf-8") as f:
    content = f.read()

updated = remove_notify_block(content)

with open(config_path, "w", encoding="utf-8") as f:
    f.write(updated)
PY
    info "Removed Codex notify block"
  fi
}

if [ "$TARGET" = "claude" ] || [ "$TARGET" = "all" ]; then
  remove_claude
fi

if [ "$TARGET" = "codex" ] || [ "$TARGET" = "all" ]; then
  remove_codex
fi

if [ ! -f "$CLAUDE_WRAPPER" ] && [ ! -f "$CODEX_WRAPPER" ] && [ -d "$BUNDLE_DIR" ]; then
  rm -rf "$BUNDLE_DIR"
  info "Removed shared bundle"
fi

echo ""
echo -e "  ${GREEN}Uninstall complete.${NC}"
echo ""
echo "  terminal-notifier was left installed. To remove it:"
echo "    brew uninstall terminal-notifier"
echo ""
