# Claude Code Configuration — Agency Swarm

> Design skills submodule for jock3/Agency. Provides reusable UI/UX skills symlinked into `.claude/skills/`.

## Behavioral Rules (Always Enforced)

- Do what has been asked; nothing more, nothing less
- NEVER create files unless they're absolutely necessary for achieving your goal
- ALWAYS prefer editing an existing file to creating a new one
- NEVER proactively create documentation files (*.md) or README files unless explicitly requested
- NEVER save working files, text/mds, or tests to the root folder
- ALWAYS read a file before editing it
- NEVER commit secrets, credentials, or .env files

## Scope

This submodule lives at `.swarm/` inside jock3/Agency. Its skills are symlinked into
`.claude/skills/` so Claude Code picks them up automatically.

### Provided Skills

| Skill | Description |
|-------|-------------|
| `dark-theme-design` | Dark-mode design tokens and patterns |
| `tailwind-component-patterns` | Reusable Tailwind component conventions |
| `board-ui-patterns` | Monday.com-style kanban / board UIs |
| `nextjs-supabase` | Next.js App Router + Supabase integration patterns |
| `design-research` | User research and design decision documentation |

## File Organization

- `/.claude/skills/` — skill definition files (`SKILL.md`)
- `/.claude/helpers/` — hook scripts
- `/.claude/settings.template.json` — settings template for consumers
- `/bootstrap.sh` — one-shot setup script
