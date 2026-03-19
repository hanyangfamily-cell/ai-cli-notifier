# ai-cli-notifier

**Native macOS notifications for Claude CLI and Codex CLI.**

> Stop staring at the terminal. Get a notification when your AI coding agent finishes a turn, with a readable summary instead of a generic "done" message.

[中文文档](./README.zh-CN.md)

<p align="center">
  <img src="assets/demo.png" alt="Notification showing an AI CLI response summary" width="400">
</p>

## Features

- **Claude CLI + Codex CLI** - one project supports both
- **Smart summaries** - extracts the meaningful final line when possible
- **Auto-detect install** - configures installed CLIs automatically
- **One-command setup** - works with `curl | bash` or `npx`
- **Lightweight runtime** - bash + built-in `python3` + `terminal-notifier`
- **Future-ready structure** - macOS now, Linux/Windows adapters later

## Install

### Option 1: Shell (recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/hanyangfamily-cell/ai-cli-notifier/main/install.sh | bash
```

By default the installer:

- detects whether `claude` and/or `codex` are installed
- installs `terminal-notifier` if needed
- enables all detected targets

Install a specific target:

```bash
curl -fsSL https://raw.githubusercontent.com/hanyangfamily-cell/ai-cli-notifier/main/install.sh | bash -s -- --target codex
```

Valid values: `auto`, `claude`, `codex`, `all`

### Option 2: npx

```bash
npx ai-cli-notifier
```

Pass installer arguments through `npx` too:

```bash
npx ai-cli-notifier --target claude
```

## What Gets Configured

### Claude CLI

- installs a wrapper at `~/.claude/hooks/ai-cli-notifier.sh`
- registers it under `~/.claude/settings.json` in `hooks.Stop`

### Codex CLI

- installs a wrapper at `~/.codex/ai-cli-notifier.sh`
- adds a managed `notify = [...]` block to `~/.codex/config.toml`

## How It Works

The project installs a shared bundle into `~/.ai-cli-notifier/`.

- `Claude CLI` sends its stop hook payload to the Claude adapter
- `Codex CLI` sends its notify payload to the Codex adapter
- both adapters call the same summary extractor
- the macOS backend sends the final notification with `terminal-notifier`

## Manual Setup

### Claude CLI

Add this hook to `~/.claude/settings.json`:

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "~/.claude/hooks/ai-cli-notifier.sh",
            "async": true
          }
        ]
      }
    ]
  }
}
```

### Codex CLI

Add this block to `~/.codex/config.toml`:

```toml
# >>> ai-cli-notifier codex >>>
notify = ["/Users/YOUR_NAME/.codex/ai-cli-notifier.sh"]
# <<< ai-cli-notifier codex <<<
```

## Configuration

Tool-agnostic environment variables:

| Variable | Default | Description |
|----------|---------|-------------|
| `AI_CLI_NOTIFIER_TITLE` | CLI-specific title | Override notification title |
| `AI_CLI_NOTIFIER_SOUND` | `default` | macOS notification sound |

Claude backward-compatible variables still work:

- `CLAUDE_NOTIFIER_TITLE`
- `CLAUDE_NOTIFIER_SOUND`

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/hanyangfamily-cell/ai-cli-notifier/main/uninstall.sh | bash
```

Or remove only one target:

```bash
bash uninstall.sh --target codex
```

## Requirements

- macOS
- `python3`
- [Homebrew](https://brew.sh) for auto-installing `terminal-notifier`
- [Claude CLI](https://docs.anthropic.com/en/docs/claude-code) and/or [Codex CLI](https://developers.openai.com/codex)

## Repository Publishing

This repository is prepared for:

- GitHub repo: `hanyangfamily-cell/ai-cli-notifier`
- npm package: `ai-cli-notifier`

If you publish under a different GitHub account, update:

- `package.json`
- `install.sh`
- this README
- `README.zh-CN.md`

## License

MIT
