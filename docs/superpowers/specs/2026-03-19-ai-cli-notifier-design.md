# ai-cli-notifier Design

**Date:** 2026-03-19

## Goal

Turn the existing Claude-only notifier into a unified `ai-cli-notifier` project that supports:

- Claude CLI via `~/.claude/settings.json` `hooks.Stop`
- Codex CLI via `~/.codex/config.toml` `notify`
- macOS notifications today
- Linux/Windows notifier adapters later without reshaping the whole project

## Product Shape

The project remains a lightweight installable utility with two user entry points:

- `curl ... | bash` for one-command install
- `npx ai-cli-notifier` for npm users

The installer auto-detects installed CLIs and configures all matching targets by default. Advanced users can pass `--target claude`, `--target codex`, or `--target all`.

## Architecture

The codebase is split into four layers:

1. `lib/core/`
   - Shared summary extraction logic
   - Shared JSON parsing helpers
2. `lib/adapters/`
   - CLI-specific entry points for Claude and Codex payloads
3. `lib/platform/`
   - OS-specific notification delivery
4. `lib/install/`
   - Shared detection and configuration helpers used by install/uninstall scripts

This keeps Claude-specific and Codex-specific payload handling isolated while preserving one summary pipeline and one macOS notification implementation.

## Data Flow

### Claude CLI

1. Claude runs a `Stop` hook.
2. `lib/adapters/claude-hook.sh` reads the JSON payload from stdin.
3. Shared Python summarizer extracts a meaningful message.
4. `lib/platform/macos-notify.sh` sends the native notification.

### Codex CLI

1. Codex runs the configured `notify` command after the agent finishes a turn.
2. `lib/adapters/codex-notify.sh` reads the JSON payload from argv or stdin.
3. Shared Python summarizer extracts a meaningful message from Codex event fields.
4. `lib/platform/macos-notify.sh` sends the native notification.

## Configuration Strategy

### Claude

- Install hook script under `~/.claude/hooks/ai-cli-notifier.sh`
- Register it in `~/.claude/settings.json`
- Preserve existing config and append only if missing

### Codex

- Install notify script under `~/.codex/ai-cli-notifier.sh`
- Add or update a managed block in `~/.codex/config.toml`
- Preserve unrelated config while making install/uninstall idempotent

The managed TOML block is bounded by comment markers so uninstall can safely remove only this project's config.

## Notification Behavior

The notifier uses environment variables with tool-agnostic names:

- `AI_CLI_NOTIFIER_TITLE`
- `AI_CLI_NOTIFIER_SOUND`

Claude-specific names remain accepted for backward compatibility in the Claude adapter.

## Compatibility

- Current runtime target: macOS
- Notification transport: `terminal-notifier`
- Future platform adapters:
  - Linux: `notify-send`
  - Windows: PowerShell toast or BurntToast

The platform layer chooses the correct backend, but only macOS is wired in this version.

## Error Handling

- Missing notifier binary: exit silently in runtime adapters
- Malformed CLI payload: fallback to generic completion message
- Config mutation failure: installer prints manual fallback snippets
- Unsupported OS: installer exits with clear guidance

## Testing

Use built-in Python `unittest` with no extra dependencies.

Primary tests:

- Claude payload summary extraction
- Codex payload summary extraction
- Fallback summary behavior
- Managed Codex config block insertion and removal

## Release Readiness

The repository should be publish-ready after the refactor:

- package renamed to `ai-cli-notifier`
- docs updated in English and Chinese
- install script URLs updated to the new GitHub repository naming pattern
- README explains both Claude and Codex setup paths
