#!/usr/bin/env bash
# bootstrap.sh — wire jock3/swarm as a submodule and symlink skills
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
SWARM_DIR="$REPO_ROOT/.swarm"
SKILLS_DIR="$REPO_ROOT/.claude/skills"

# ── 1. Add submodule if not already present ────────────────────────────────────
if [ ! -f "$REPO_ROOT/.gitmodules" ] || ! grep -q 'jock3/swarm' "$REPO_ROOT/.gitmodules"; then
  echo "Adding jock3/swarm as submodule at .swarm/ …"
  git -C "$REPO_ROOT" submodule add https://github.com/jock3/swarm.git .swarm
else
  echo ".swarm submodule already registered, updating …"
  git -C "$REPO_ROOT" submodule update --init --recursive .swarm
fi

# ── 2. Symlink skills ─────────────────────────────────────────────────────────
mkdir -p "$SKILLS_DIR"

for skill_dir in "$SWARM_DIR"/.claude/skills/*/; do
  skill_name="$(basename "$skill_dir")"
  target="$SKILLS_DIR/$skill_name"
  if [ -L "$target" ]; then
    echo "  symlink already exists: .claude/skills/$skill_name"
  elif [ -d "$target" ]; then
    echo "  directory already exists (not a symlink): .claude/skills/$skill_name — skipping"
  else
    ln -s "$skill_dir" "$target"
    echo "  linked: .claude/skills/$skill_name → $skill_dir"
  fi
done

# ── 3. Optionally seed settings.json ─────────────────────────────────────────
SETTINGS_SRC="$SWARM_DIR/.claude/settings.template.json"
SETTINGS_DST="$REPO_ROOT/.claude/settings.json"
if [ ! -f "$SETTINGS_DST" ] && [ -f "$SETTINGS_SRC" ]; then
  echo "Seeding .claude/settings.json from template …"
  cp "$SETTINGS_SRC" "$SETTINGS_DST"
  echo "  Edit $SETTINGS_DST to set your API keys and customise permissions."
fi

echo ""
echo "✓  Agency swarm bootstrap complete."
echo "   Skills available in .claude/skills/:"
for skill_dir in "$SWARM_DIR"/.claude/skills/*/; do
  echo "     • $(basename "$skill_dir")"
done
