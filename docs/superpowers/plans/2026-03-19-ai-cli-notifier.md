# ai-cli-notifier Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Refactor the existing Claude-only notifier into a publishable `ai-cli-notifier` package that supports both Claude CLI and Codex CLI on macOS with future-ready platform adapters.

**Architecture:** Split the project into shared summary and notification layers, then add thin Claude and Codex adapter scripts plus installer logic for each CLI. Keep the package lightweight, shell-first, and dependency-free at runtime beyond built-in Python and the platform notifier binary.

**Tech Stack:** Bash, Python 3 stdlib, Node.js for npm launcher

---

### Task 1: Add failing tests for shared summary extraction

**Files:**
- Create: `tests/test_summary.py`
- Test: `tests/test_summary.py`

- [ ] **Step 1: Write the failing test**

```python
def test_extracts_claude_summary():
    ...

def test_extracts_codex_summary():
    ...
```

- [ ] **Step 2: Run test to verify it fails**

Run: `python3 -m unittest tests.test_summary -v`
Expected: FAIL because shared summary module does not exist yet

- [ ] **Step 3: Write minimal implementation**

Create a shared Python module that can normalize Claude and Codex payloads and return a single summary string.

- [ ] **Step 4: Run test to verify it passes**

Run: `python3 -m unittest tests.test_summary -v`
Expected: PASS

### Task 2: Add failing tests for managed Codex config editing

**Files:**
- Create: `tests/test_codex_config.py`
- Test: `tests/test_codex_config.py`

- [ ] **Step 1: Write the failing test**

```python
def test_adds_managed_notify_block():
    ...

def test_removes_managed_notify_block():
    ...
```

- [ ] **Step 2: Run test to verify it fails**

Run: `python3 -m unittest tests.test_codex_config -v`
Expected: FAIL because config helper does not exist yet

- [ ] **Step 3: Write minimal implementation**

Create a Python helper that inserts or removes a bounded managed block in `config.toml`.

- [ ] **Step 4: Run test to verify it passes**

Run: `python3 -m unittest tests.test_codex_config -v`
Expected: PASS

### Task 3: Implement adapters and macOS notification backend

**Files:**
- Create: `lib/adapters/claude-hook.sh`
- Create: `lib/adapters/codex-notify.sh`
- Create: `lib/platform/macos-notify.sh`
- Create: `lib/core/summary.py`
- Modify: `hook.sh`

- [ ] **Step 1: Wire Claude adapter to shared summary and notifier**
- [ ] **Step 2: Wire Codex adapter to shared summary and notifier**
- [ ] **Step 3: Keep `hook.sh` as a backward-compatible wrapper**
- [ ] **Step 4: Run focused tests**

Run: `python3 -m unittest tests.test_summary -v`
Expected: PASS

### Task 4: Rewrite install and uninstall flows

**Files:**
- Modify: `install.sh`
- Modify: `uninstall.sh`
- Create: `lib/install/codex_config.py`

- [ ] **Step 1: Auto-detect `claude` and `codex` binaries**
- [ ] **Step 2: Install scripts into `~/.claude` and `~/.codex` paths**
- [ ] **Step 3: Make install/uninstall idempotent**
- [ ] **Step 4: Run config helper tests**

Run: `python3 -m unittest tests.test_codex_config -v`
Expected: PASS

### Task 5: Rename package and publish docs

**Files:**
- Modify: `package.json`
- Modify: `bin/cli.js`
- Modify: `README.md`
- Modify: `README.zh-CN.md`

- [ ] **Step 1: Rename npm package to `ai-cli-notifier`**
- [ ] **Step 2: Update GitHub/curl/npx instructions**
- [ ] **Step 3: Document Claude and Codex support**
- [ ] **Step 4: Document publish placeholders where repo URL is user-specific**

### Task 6: Verify end-to-end behavior

**Files:**
- Test: `tests/test_summary.py`
- Test: `tests/test_codex_config.py`

- [ ] **Step 1: Run unit tests**

Run: `python3 -m unittest discover -s tests -v`
Expected: PASS

- [ ] **Step 2: Run installer help/smoke checks**

Run: `bash install.sh --help`
Expected: exit 0 with usage output

- [ ] **Step 3: Review repo diff and docs**

Run: `git diff --stat`
Expected: only intended project files changed
