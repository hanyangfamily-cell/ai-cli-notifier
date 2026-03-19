import re


CODEX_BLOCK_START = "# >>> ai-cli-notifier codex >>>"
CODEX_BLOCK_END = "# <<< ai-cli-notifier codex <<<"
CODex_BLOCK_END = CODEX_BLOCK_END


def ensure_notify_block(content, script_path):
    cleaned = remove_notify_block(content).rstrip()
    block = _build_block(script_path)
    if cleaned:
        return cleaned + "\n\n" + block + "\n"
    return block + "\n"


def remove_notify_block(content):
    pattern = re.compile(
        r"\n?%s.*?%s\n?" % (re.escape(CODEX_BLOCK_START), re.escape(CODEX_BLOCK_END)),
        re.DOTALL,
    )
    updated = re.sub(pattern, "\n", content)
    updated = re.sub(r"\n{3,}", "\n\n", updated)
    return updated.rstrip() + ("\n" if updated.strip() else "")


def _build_block(script_path):
    escaped_path = script_path.replace("\\", "\\\\").replace('"', '\\"')
    return "\n".join(
        [
            CODEX_BLOCK_START,
            'notify = ["%s"]' % escaped_path,
            CODEX_BLOCK_END,
        ]
    )
