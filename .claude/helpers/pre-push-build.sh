#!/usr/bin/env bash
# pre-push-build.sh — run type-check and lint before push
# Invoked by the git pre-push hook or Claude Code's PreToolUse/Bash hook.
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"

echo "[pre-push] running build checks …"

# ── Next.js apps ────────────────────────────────────────────────────────────
for app_dir in "$REPO_ROOT"/apps/*/; do
  pkg="$app_dir/package.json"
  [ -f "$pkg" ] || continue
  app_name="$(basename "$app_dir")"

  if node -e "require('$pkg').scripts['type-check']" 2>/dev/null; then
    echo "  [pre-push] type-check: $app_name"
    (cd "$app_dir" && npm run type-check --if-present)
  fi

  if node -e "require('$pkg').scripts['lint']" 2>/dev/null; then
    echo "  [pre-push] lint: $app_name"
    (cd "$app_dir" && npm run lint --if-present)
  fi
done

# ── V3 packages ──────────────────────────────────────────────────────────────
for pkg_dir in "$REPO_ROOT"/v3/@claude-flow/*/; do
  pkg="$pkg_dir/package.json"
  [ -f "$pkg" ] || continue
  pkg_name="$(basename "$pkg_dir")"

  if node -e "require('$pkg').scripts['build']" 2>/dev/null; then
    echo "  [pre-push] build: $pkg_name"
    (cd "$pkg_dir" && npm run build --if-present 2>&1 | tail -5)
  fi
done

echo "[pre-push] all checks passed."
