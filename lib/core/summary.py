import json
import re


FALLBACK_MESSAGE = "Task completed"

_SUMMARY_PATTERNS = [
    re.compile(r"🗣️\s*\w+:\s*(.+)"),
    re.compile(r"📋\s*SUMMARY:\s*(.+)"),
]
_DECORATION_RE = re.compile(r"^[\s\-=*_`#>|:]+$")


def extract_summary(payload, source=None):
    data = _normalize_payload(payload)
    text = _pick_text(data, source)
    if not text:
        return FALLBACK_MESSAGE

    for pattern in _SUMMARY_PATTERNS:
        match = pattern.search(text)
        if match:
            return _clean_line(match.group(1))

    lines = []
    for raw_line in text.splitlines():
        line = _clean_line(raw_line)
        if not line or _DECORATION_RE.match(line):
            continue
        lines.append(line)

    if not lines:
        return FALLBACK_MESSAGE

    return lines[-1][:200] or FALLBACK_MESSAGE


def _normalize_payload(payload):
    if isinstance(payload, dict):
        return payload

    if isinstance(payload, str):
        payload = payload.strip()
        if not payload:
            return {}
        try:
            parsed = json.loads(payload)
        except Exception:
            return {"message": payload}
        return parsed if isinstance(parsed, dict) else {"message": str(parsed)}

    return {}


def _pick_text(data, source):
    candidates = []

    if source == "claude":
        candidates.extend(
            [
                data.get("last_assistant_message"),
                data.get("message"),
            ]
        )
    elif source == "codex":
        candidates.extend(
            [
                data.get("last_agent_message"),
                data.get("message"),
                data.get("summary"),
            ]
        )

    candidates.extend(
        [
            data.get("last_assistant_message"),
            data.get("last_agent_message"),
            data.get("message"),
            data.get("summary"),
            data.get("content"),
        ]
    )

    for candidate in candidates:
        text = _extract_text(candidate)
        if text:
            return text

    return ""


def _clean_line(line):
    cleaned = line.strip()
    cleaned = re.sub(r"^\*\*(.+)\*\*$", r"\1", cleaned)
    cleaned = re.sub(r"^\*(.+)\*$", r"\1", cleaned)
    cleaned = re.sub(r"^[-*]\s+", "", cleaned)
    cleaned = re.sub(r"^`(.+)`$", r"\1", cleaned)
    return cleaned.strip()[:200]


def _extract_text(value):
    if isinstance(value, str):
        return value.strip()

    if isinstance(value, list):
        lines = []
        for item in value:
            text = _extract_text(item)
            if text:
                lines.append(text)
        return "\n".join(lines).strip()

    if isinstance(value, dict):
        ordered_keys = [
            "text",
            "message",
            "summary",
            "content",
            "value",
        ]
        for key in ordered_keys:
            if key in value:
                text = _extract_text(value.get(key))
                if text:
                    return text

        for item in value.values():
            text = _extract_text(item)
            if text:
                return text

    return ""
