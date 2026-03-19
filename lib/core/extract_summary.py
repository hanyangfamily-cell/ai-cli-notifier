#!/usr/bin/env python3
import argparse
import os
import sys


CURRENT_DIR = os.path.dirname(os.path.abspath(__file__))
if CURRENT_DIR not in sys.path:
    sys.path.insert(0, CURRENT_DIR)

from summary import extract_summary


def main():
    parser = argparse.ArgumentParser(description="Extract a notifier summary from CLI payload JSON.")
    parser.add_argument("--source", choices=["claude", "codex"], default=None)
    parser.add_argument("payload", nargs="?")
    args = parser.parse_args()

    payload = args.payload
    if payload is None:
        payload = sys.stdin.read()

    print(extract_summary(payload, source=args.source))


if __name__ == "__main__":
    main()
