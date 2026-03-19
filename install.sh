#!/bin/bash

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}[✓]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }

REPO_SLUG="${AI_CLI_NOTIFIER_REPO:-hanyangfamily-cell/ai-cli-notifier}"
REPO_REF="${AI_CLI_NOTIFIER_REF:-main}"
RAW_BASE="https://raw.githubusercontent.com/$REPO_SLUG/$REPO_REF"

BUNDLE_DIR="$HOME/.ai-cli-notifier"
CLAUDE_DIR="$HOME/.claude"
CLAUDE_WRAPPER="$CLAUDE_DIR/hooks/ai-cli-notifier.sh"
CLAUDE_SETTINGS="$CLAUDE_DIR/settings.json"
CODEX_DIR="$HOME/.codex"
CODEX_WRAPPER="$CODEX_DIR/ai-cli-notifier.sh"
CODEX_CONFIG="$CODEX_DIR/config.toml"

TARGET="auto"

print_usage() {
  cat <<EOF
ai-cli-notifier installer

Usage:
  bash install.sh [--target auto|claude|codex|all]

Options:
  --target   Install for a specific CLI target (default: auto)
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
  auto|claude|codex|all) ;;
  *) error "Invalid --target value: $TARGET" ;;
esac

echo ""
echo "  ╔═══════════════════════════════════════╗"
echo "  ║         ai-cli-notifier installer    ║"
echo "  ║   Claude CLI + Codex CLI notifier    ║"
echo "  ╚═══════════════════════════════════════╝"
echo ""

if [[ "$(uname)" != "Darwin" ]]; then
  error "This version currently supports macOS only."
fi
info "macOS detected"

if ! command -v python3 >/dev/null 2>&1; then
  error "python3 is required but not found."
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

copy_or_download() {
  local rel_path="$1"
  local dest="$2"

  mkdir -p "$(dirname "$dest")"

  if [ -f "$SCRIPT_DIR/$rel_path" ]; then
    cp "$SCRIPT_DIR/$rel_path" "$dest"
  else
    curl -fsSL "$RAW_BASE/$rel_path" -o "$dest"
  fi
}

ensure_terminal_notifier() {
  if command -v terminal-notifier >/dev/null 2>&1; then
    info "terminal-notifier already installed"
    return
  fi

  if [ -x /opt/homebrew/bin/terminal-notifier ] || [ -x /usr/local/bin/terminal-notifier ]; then
    info "terminal-notifier already installed"
    return
  fi

  if ! command -v brew >/dev/null 2>&1; then
    error "Homebrew not found. Install it first: https://brew.sh"
  fi

  warn "Installing terminal-notifier via Homebrew..."
  brew install terminal-notifier
  info "terminal-notifier installed"
}

resolve_targets() {
  if [ "$TARGET" = "claude" ]; then
    TARGETS=("claude")
    return
  fi

  if [ "$TARGET" = "codex" ]; then
    TARGETS=("codex")
    return
  fi

  if [ "$TARGET" = "all" ]; then
    TARGETS=("claude" "codex")
    return
  fi

  TARGETS=()

  if command -v claude >/dev/null 2>&1 || [ -d "$CLAUDE_DIR" ]; then
    TARGETS+=("claude")
  fi

  if command -v codex >/dev/null 2>&1 || [ -d "$CODEX_DIR" ]; then
    TARGETS+=("codex")
  fi

  if [ "${#TARGETS[@]}" -eq 0 ]; then
    error "No supported CLI detected. Install Claude CLI or Codex CLI first, or rerun with --target."
  fi
}

install_bundle() {
  local files=(
    "lib/__init__.py"
    "lib/core/__init__.py"
    "lib/core/summary.py"
    "lib/core/extract_summary.py"
    "lib/install/__init__.py"
    "lib/install/claude_settings.py"
    "lib/install/codex_config.py"
    "lib/platform/macos-notify.sh"
    "lib/platform/linux-notify.sh"
    "lib/platform/windows-notify.sh"
    "lib/adapters/claude-hook.sh"
    "lib/adapters/codex-notify.sh"
  )

  mkdir -p "$BUNDLE_DIR"

  local file
  for file in "${files[@]}"; do
    copy_or_download "$file" "$BUNDLE_DIR/$file"
  done

  chmod +x \
    "$BUNDLE_DIR/lib/core/extract_summary.py" \
    "$BUNDLE_DIR/lib/platform/macos-notify.sh" \
    "$BUNDLE_DIR/lib/platform/linux-notify.sh" \
    "$BUNDLE_DIR/lib/platform/windows-notify.sh" \
    "$BUNDLE_DIR/lib/adapters/claude-hook.sh" \
    "$BUNDLE_DIR/lib/adapters/codex-notify.sh"

  info "Installed shared bundle to $BUNDLE_DIR"
}

write_wrapper() {
  local wrapper_path="$1"
  local target_name="$2"

  mkdir -p "$(dirname "$wrapper_path")"
  cat > "$wrapper_path" <<EOF
#!/bin/bash
set -euo pipefail
exec "$BUNDLE_DIR/lib/adapters/$target_name" "\$@"
EOF
  chmod +x "$wrapper_path"
}

configure_claude() {
  mkdir -p "$CLAUDE_DIR/hooks"
  write_wrapper "$CLAUDE_WRAPPER" "claude-hook.sh"

  python3 - "$CLAUDE_SETTINGS" "$CLAUDE_WRAPPER" "$BUNDLE_DIR" <<'PY'
import json
import os
import sys

settings_path, hook_path, bundle_dir = sys.argv[1], sys.argv[2], sys.argv[3]
sys.path.insert(0, os.path.join(bundle_dir, "lib"))

from install.claude_settings import ensure_stop_hook

if os.path.exists(settings_path):
    with open(settings_path, "r", encoding="utf-8") as f:
        data = json.load(f)
else:
    data = {}

updated = ensure_stop_hook(data, hook_path)

with open(settings_path, "w", encoding="utf-8") as f:
    json.dump(updated, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY

  info "Claude CLI hook installed"
}

configure_codex() {
  mkdir -p "$CODEX_DIR"
  write_wrapper "$CODEX_WRAPPER" "codex-notify.sh"

  if python3 - "$CODEX_CONFIG" "$CODEX_WRAPPER" "$BUNDLE_DIR" <<'PY'
import os
import re
import sys

config_path, wrapper_path, bundle_dir = sys.argv[1], sys.argv[2], sys.argv[3]
sys.path.insert(0, os.path.join(bundle_dir, "lib"))

from install.codex_config import ensure_notify_block, remove_notify_block

if os.path.exists(config_path):
    with open(config_path, "r", encoding="utf-8") as f:
        content = f.read()
else:
    content = ""

without_managed = remove_notify_block(content)
if re.search(r"(?m)^[ \t]*notify[ \t]*=", without_managed):
    raise SystemExit(3)

updated = ensure_notify_block(content, wrapper_path)
with open(config_path, "w", encoding="utf-8") as f:
    f.write(updated)
PY
  then
    info "Codex CLI notify command installed"
  else
    status="$?"
    if [ "$status" = "3" ]; then
      warn "Codex config already has an unmanaged notify entry; skipping automatic edit."
      echo ""
      echo "  Add this block manually to $CODEX_CONFIG:"
      echo ""
      echo "  # >>> ai-cli-notifier codex >>>"
      echo "  notify = [\"$CODEX_WRAPPER\"]"
      echo "  # <<< ai-cli-notifier codex <<<"
      echo ""
    else
      error "Failed to update $CODEX_CONFIG"
    fi
  fi
}

send_test_notification() {
  "$BUNDLE_DIR/lib/platform/macos-notify.sh" \
    "Notifications enabled for supported AI CLIs." \
    "AI CLI Notifier" \
    "default"
  info "Test notification sent"
}

resolve_targets
ensure_terminal_notifier
install_bundle

for target_name in "${TARGETS[@]}"; do
  case "$target_name" in
    claude) configure_claude ;;
    codex) configure_codex ;;
  esac
done

send_test_notification

echo ""
echo -e "  ${GREEN}Installation complete!${NC}"
echo ""
echo "  Installed targets: ${TARGETS[*]}"
echo "  Shared bundle: $BUNDLE_DIR"
echo ""
echo "  Environment variables:"
echo "    AI_CLI_NOTIFIER_TITLE  - override notification title"
echo "    AI_CLI_NOTIFIER_SOUND  - override notification sound"
echo ""
echo "  Backward-compatible Claude variables still work:"
echo "    CLAUDE_NOTIFIER_TITLE"
echo "    CLAUDE_NOTIFIER_SOUND"
echo ""
echo "  To uninstall:"
echo "    curl -fsSL $RAW_BASE/uninstall.sh | bash"
echo ""
