#!/bin/bash
# Installs Robin's dependencies into .venv in Claude Code cloud sessions, so the
# CI checks (pyflakes, unittest) run without a manual install. Same install as
# .github/workflows/pr-checks.yml: requirements.txt plus pyflakes. Tor is not
# installed; the test suite does not reach the network.
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# Reinstall only when this script or requirements.txt has changed. The hash
# file lives in .venv (gitignored), so it disappears with the packages in a
# fresh container.
hashes=.venv/.session-start.sha256
if ! sha256sum --check --status "$hashes" 2>/dev/null; then
  rm -f "$hashes"
  [ -x .venv/bin/python ] || python3 -m venv .venv
  .venv/bin/python -m pip install --quiet --disable-pip-version-check -r requirements.txt pyflakes
  sha256sum .claude/hooks/session-start.sh requirements.txt > "$hashes" || rm -f "$hashes"
fi

# Put the venv first on PATH so plain python and pyflakes use it.
if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
  echo "export PATH=\"$PWD/.venv/bin:\$PATH\"" >> "$CLAUDE_ENV_FILE"
fi
