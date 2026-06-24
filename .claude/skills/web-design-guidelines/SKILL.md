---
name: web-design-guidelines
description: Reviews UI code files against Vercel's Web Interface Guidelines for compliance. Use when the user asks to review UI, check accessibility, audit design, or validate against web interface standards. Fetches the latest guidelines from the Vercel Labs repository and reports violations in file:line format.
version: 1.0.0
author: Vercel
---

# Web Design Guidelines

## What This Skill Does

Audits UI code against the [Vercel Labs Web Interface Guidelines](https://github.com/vercel-labs/web-interface-guidelines). Fetches the latest guidelines, analyzes specified files, and reports violations in terse `file:line` format.

## Trigger Phrases

Use this skill when the user says:
- "review my UI"
- "check accessibility"
- "audit design"
- "check against web guidelines"
- "validate my components"

## Workflow

1. **Fetch current guidelines** from:
   ```
   https://raw.githubusercontent.com/vercel-labs/web-interface-guidelines/main/command.md
   ```
   Always fetch fresh — do not rely on cached or memorized rules.

2. **Identify files to review.** Either use the files the user specifies, or ask: "Which files should I review?"

3. **Evaluate each file** against all fetched guidelines.

4. **Report findings** in terse format:
   ```
   src/components/Hero.tsx:42 — missing alt text on <img>
   src/components/Nav.tsx:15 — insufficient color contrast (3.1:1, min 4.5:1)
   src/pages/index.tsx:8 — heading hierarchy skips H2
   ```

## Output Format

- One finding per line
- Format: `file:line — short description of violation`
- Group by file
- No verbose explanations unless the user asks
- If no violations: "No violations found."

## Key Guideline Areas (from Vercel Labs)

Guidelines cover but are not limited to:
- Semantic HTML structure
- Heading hierarchy
- Color contrast (WCAG AA minimum)
- Interactive element accessibility (focus states, keyboard navigation)
- Image alt text
- Form labels and error states
- Responsive layout behavior
- Performance (unnecessary re-renders, large bundle imports)
- Typography and spacing consistency

Always fetch the current `command.md` to get the authoritative, up-to-date rule list before each audit.
