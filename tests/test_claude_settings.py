import json
import unittest

from lib.install.claude_settings import ensure_stop_hook, remove_stop_hook


class ClaudeSettingsTests(unittest.TestCase):
    def test_creates_minimal_stop_hook_structure(self):
        updated = ensure_stop_hook({}, "/Users/test/.claude/hooks/ai-cli-notifier.sh")

        hook = updated["hooks"]["Stop"][0]["hooks"][0]
        self.assertEqual(hook["type"], "command")
        self.assertEqual(hook["command"], "/Users/test/.claude/hooks/ai-cli-notifier.sh")
        self.assertTrue(hook["async"])

    def test_appends_hook_without_removing_existing_entries(self):
        original = {
            "hooks": {
                "Stop": [
                    {
                        "hooks": [
                            {"type": "command", "command": "/tmp/existing.sh", "async": True}
                        ]
                    }
                ]
            }
        }

        updated = ensure_stop_hook(original, "/Users/test/.claude/hooks/ai-cli-notifier.sh")
        commands = [hook["command"] for hook in updated["hooks"]["Stop"][0]["hooks"]]

        self.assertIn("/tmp/existing.sh", commands)
        self.assertIn("/Users/test/.claude/hooks/ai-cli-notifier.sh", commands)

    def test_remove_hook_only_deletes_matching_command(self):
        original = {
            "hooks": {
                "Stop": [
                    {
                        "hooks": [
                            {"type": "command", "command": "/tmp/existing.sh", "async": True},
                            {
                                "type": "command",
                                "command": "/Users/test/.claude/hooks/ai-cli-notifier.sh",
                                "async": True,
                            },
                        ]
                    }
                ]
            }
        }

        updated = remove_stop_hook(original, "/Users/test/.claude/hooks/ai-cli-notifier.sh")
        commands = [hook["command"] for hook in updated["hooks"]["Stop"][0]["hooks"]]

        self.assertEqual(commands, ["/tmp/existing.sh"])

    def test_handles_json_string_input(self):
        updated = ensure_stop_hook("{}", "/Users/test/.claude/hooks/ai-cli-notifier.sh")
        self.assertIn("hooks", updated)


if __name__ == "__main__":
    unittest.main()
