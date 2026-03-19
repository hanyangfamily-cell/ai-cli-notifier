import unittest

from lib.install.codex_config import (
    CODEX_BLOCK_START,
    CODEX_BLOCK_END,
    ensure_notify_block,
    remove_notify_block,
)


class CodexConfigTests(unittest.TestCase):
    def test_adds_managed_notify_block(self):
        original = 'model = "gpt-5.4"\n'

        updated = ensure_notify_block(original, "/Users/test/.codex/ai-cli-notifier.sh")

        self.assertIn(CODEX_BLOCK_START, updated)
        self.assertIn(CODEX_BLOCK_END, updated)
        self.assertIn('notify = ["/Users/test/.codex/ai-cli-notifier.sh"]', updated)
        self.assertIn('model = "gpt-5.4"', updated)

    def test_replaces_existing_managed_notify_block(self):
        original = """model = "gpt-5.4"

# >>> ai-cli-notifier codex >>>
notify = ["/tmp/old.sh"]
# <<< ai-cli-notifier codex <<<
"""

        updated = ensure_notify_block(original, "/Users/test/.codex/ai-cli-notifier.sh")

        self.assertEqual(updated.count(CODEX_BLOCK_START), 1)
        self.assertIn('notify = ["/Users/test/.codex/ai-cli-notifier.sh"]', updated)
        self.assertNotIn("/tmp/old.sh", updated)

    def test_removes_managed_notify_block(self):
        original = """model = "gpt-5.4"

# >>> ai-cli-notifier codex >>>
notify = ["/Users/test/.codex/ai-cli-notifier.sh"]
# <<< ai-cli-notifier codex <<<
"""

        updated = remove_notify_block(original)

        self.assertNotIn(CODEX_BLOCK_START, updated)
        self.assertNotIn("notify =", updated)
        self.assertIn('model = "gpt-5.4"', updated)


if __name__ == "__main__":
    unittest.main()
