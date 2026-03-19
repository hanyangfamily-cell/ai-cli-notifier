# ai-cli-notifier

**给 Claude CLI 和 Codex CLI 提供原生 macOS 通知。**

> 不用再盯着终端等 AI 干活。任务完成后自动弹通知，而且会尽量提取可读摘要，而不是只显示一句“完成了”。

<p align="center">
  <img src="assets/demo.png" alt="AI CLI 通知效果展示" width="400">
</p>

## 功能

- **同时支持 Claude CLI 和 Codex CLI**
- **智能摘要** - 尽量提取最后一条有意义的信息
- **自动检测安装** - 自动识别本机已安装的 CLI
- **一键安装** - 支持 `curl | bash` 和 `npx`
- **运行时很轻** - bash + 系统自带 `python3` + `terminal-notifier`
- **预留扩展结构** - 当前主打 macOS，后续可扩 Linux/Windows

## 安装

### 方式 1：Shell（推荐）

```bash
curl -fsSL https://raw.githubusercontent.com/hanyangfamily-cell/ai-cli-notifier/main/install.sh | bash
```

默认行为：

- 自动检测本机是否安装了 `claude` 和/或 `codex`
- 如有需要自动安装 `terminal-notifier`
- 把已检测到的目标全部配置好

只安装指定目标：

```bash
curl -fsSL https://raw.githubusercontent.com/hanyangfamily-cell/ai-cli-notifier/main/install.sh | bash -s -- --target codex
```

可选值：`auto`、`claude`、`codex`、`all`

### 方式 2：npx

```bash
npx ai-cli-notifier
```

也支持传安装参数：

```bash
npx ai-cli-notifier --target claude
```

## 安装后会改什么

### Claude CLI

- 安装 wrapper 到 `~/.claude/hooks/ai-cli-notifier.sh`
- 在 `~/.claude/settings.json` 的 `hooks.Stop` 中注册

### Codex CLI

- 安装 wrapper 到 `~/.codex/ai-cli-notifier.sh`
- 在 `~/.codex/config.toml` 中写入受管的 `notify = [...]` 配置块

## 原理

安装后会把共享运行时放到 `~/.ai-cli-notifier/`。

- `Claude CLI` 完成后把 stop hook payload 发给 Claude adapter
- `Codex CLI` 完成后把 notify payload 发给 Codex adapter
- 两边都走同一套摘要提取逻辑
- 最后由 macOS backend 通过 `terminal-notifier` 发系统通知

## 手动配置

### Claude CLI

在 `~/.claude/settings.json` 中加入：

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

在 `~/.codex/config.toml` 中加入：

```toml
# >>> ai-cli-notifier codex >>>
notify = ["/Users/YOUR_NAME/.codex/ai-cli-notifier.sh"]
# <<< ai-cli-notifier codex <<<
```

## 配置项

通用环境变量：

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `AI_CLI_NOTIFIER_TITLE` | 按 CLI 自动设置 | 覆盖通知标题 |
| `AI_CLI_NOTIFIER_SOUND` | `default` | macOS 通知提示音 |

为了兼容旧版 Claude 配置，也继续支持：

- `CLAUDE_NOTIFIER_TITLE`
- `CLAUDE_NOTIFIER_SOUND`

## 卸载

```bash
curl -fsSL https://raw.githubusercontent.com/hanyangfamily-cell/ai-cli-notifier/main/uninstall.sh | bash
```

只卸载单个目标：

```bash
bash uninstall.sh --target codex
```

## 依赖

- macOS
- `python3`
- [Homebrew](https://brew.sh)（用于自动安装 `terminal-notifier`）
- [Claude CLI](https://docs.anthropic.com/en/docs/claude-code) 和/或 [Codex CLI](https://developers.openai.com/codex)

## 发布说明

当前仓库已经按下面的发布目标整理：

- GitHub 仓库：`hanyangfamily-cell/ai-cli-notifier`
- npm 包名：`ai-cli-notifier`

如果你最后发布到别的 GitHub 账号，需要同步修改：

- `package.json`
- `install.sh`
- `README.md`
- `README.zh-CN.md`

## License

MIT
