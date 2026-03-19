import json
import unittest

from lib.core.summary import extract_summary


class SummaryTests(unittest.TestCase):
    def test_extracts_claude_summary_from_marker(self):
        payload = {
            "last_assistant_message": "Working...\n📋 SUMMARY: Claude finished updating the installer.\n"
        }

        self.assertEqual(
            extract_summary(payload, source="claude"),
            "Claude finished updating the installer.",
        )

    def test_extracts_codex_summary_from_last_agent_message(self):
        payload = {
            "type": "agent-turn-complete",
            "last_agent_message": "Done.\n\nUpdated README and install flow for Codex support.",
        }

        self.assertEqual(
            extract_summary(payload, source="codex"),
            "Updated README and install flow for Codex support.",
        )

    def test_falls_back_when_payload_is_unusable(self):
        self.assertEqual(
            extract_summary({"message": ""}, source="codex"),
            "Task completed",
        )

    def test_extracts_summary_from_nested_payload(self):
        payload = {
            "last_agent_message": {
                "content": [
                    {"type": "text", "text": "Plan updated."},
                    {"type": "text", "text": "Implemented Codex notify support."},
                ]
            }
        }

        self.assertEqual(
            extract_summary(payload, source="codex"),
            "Implemented Codex notify support.",
        )

    def test_accepts_json_string_payload(self):
        payload = json.dumps(
            {
                "last_assistant_message": "First line\nSecond useful line",
            }
        )

        self.assertEqual(extract_summary(payload), "Second useful line")


if __name__ == "__main__":
    unittest.main()
