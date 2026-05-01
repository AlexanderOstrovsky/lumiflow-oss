#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

if [ -f "$REPO_ROOT/scripts/pre-commit.sh" ]; then
  if [ -f "$REPO_ROOT/backend/scripts/install-git-hooks.sh" ]; then
    bash "$REPO_ROOT/backend/scripts/install-git-hooks.sh"
    exit 0
  fi

  HOOK_PATH="$(git rev-parse --git-path hooks/pre-commit)"
  mkdir -p "$(dirname "$HOOK_PATH")"
  cat > "$HOOK_PATH" <<'HOOK'
#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$REPO_ROOT"

exec bash scripts/pre-commit.sh "$@"
HOOK
  chmod +x "$HOOK_PATH"
  echo "Installed pre-commit hook at $HOOK_PATH"
  exit 0
fi

cd "$REPO_ROOT"
uv run pre-commit install --hook-type pre-commit
