import copy
import json


def ensure_stop_hook(data, hook_path):
    config = _normalize(data)
    hooks = config.setdefault("hooks", {})
    stop = hooks.setdefault("Stop", [])

    if not isinstance(stop, list):
        stop = []
        hooks["Stop"] = stop

    if stop and isinstance(stop[0], dict) and isinstance(stop[0].get("hooks"), list):
        group = stop[0]
    else:
        group = {"hooks": []}
        stop.insert(0, group)

    entries = group.setdefault("hooks", [])
    if not any(entry.get("command") == hook_path for entry in entries if isinstance(entry, dict)):
        entries.append({"type": "command", "command": hook_path, "async": True})

    return config


def remove_stop_hook(data, hook_path):
    config = _normalize(data)
    stop = config.get("hooks", {}).get("Stop", [])
    if not isinstance(stop, list):
        return config

    for group in stop:
        if isinstance(group, dict) and isinstance(group.get("hooks"), list):
            group["hooks"] = [
                entry
                for entry in group["hooks"]
                if not (isinstance(entry, dict) and entry.get("command") == hook_path)
            ]

    return config


def _normalize(data):
    if isinstance(data, str):
        try:
            parsed = json.loads(data)
        except Exception:
            return {}
        return parsed if isinstance(parsed, dict) else {}

    if isinstance(data, dict):
        return copy.deepcopy(data)

    return {}
