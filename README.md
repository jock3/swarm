# Agency Swarm

Design-skills submodule for [jock3/Agency](https://github.com/jock3/Agency).

Provides reusable Claude Code skills for dark-theme UI, Tailwind patterns, board
interfaces, and Next.js + Supabase integration — extracted from the Agency project
so they can be shared across repos.

## Quick start

```bash
# From your consumer repo root:
bash .swarm/bootstrap.sh
```

The bootstrap script:
1. Registers `jock3/swarm` as a git submodule at `.swarm/`
2. Symlinks each skill into `.claude/skills/`
3. Optionally copies `.claude/settings.template.json` → `.claude/settings.json`

> **Windows note:** `ln -s` in Git Bash silently copies instead of linking unless
> Developer Mode is enabled (or you run with `MSYS=winsymlinks:nativestrict`).
> Copied skills won't pick up submodule updates — re-run bootstrap after pulling.

## Skills

| Skill | Trigger when... |
|-------|----------------|
| `dark-theme-design` | Building dark-mode UIs, choosing color tokens |
| `tailwind-component-patterns` | Creating reusable Tailwind components |
| `board-ui-patterns` | Building kanban boards, status columns, drag-and-drop |
| `nextjs-supabase` | Integrating Next.js App Router with Supabase |
| `design-research` | Documenting design decisions, running competitor analysis |

This repo stays deliberately small: a skill is added only after it has proven
useful in a real project, and every skill here is loaded into every consumer
session — so each addition must earn its context cost.

## Structure

```
.swarm/
├── CLAUDE.md
├── README.md
├── bootstrap.sh
├── .claude/
│   ├── settings.template.json
│   ├── helpers/
│   │   └── pre-push-build.sh
│   └── skills/
│       ├── dark-theme-design/SKILL.md
│       ├── tailwind-component-patterns/SKILL.md
│       ├── board-ui-patterns/SKILL.md
│       ├── nextjs-supabase/SKILL.md
│       └── design-research/SKILL.md
```
