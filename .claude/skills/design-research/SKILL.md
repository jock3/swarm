---
name: design-research
description: |
  Design research process: competitor analysis, design decision logging,
  and pattern extraction for UI/UX work in the Agency project.
---

# Design Research

Process for capturing design decisions, running lightweight competitor
analysis, and extracting reusable patterns from reference products.

## Decision Log Format

For each significant UI decision, record:

```markdown
## [Component / Feature] — [date]

**Problem**: What user need or pain point does this address?
**Options considered**:
  1. Option A — pros / cons
  2. Option B — pros / cons
**Decision**: Which option and why
**Reference**: Links to competitors / Dribbble / Figma inspiration
**Open questions**: What might we revisit later?
```

## Competitor Analysis Template

When researching a UI pattern (e.g. board view, task detail panel):

1. **Identify 3–5 reference products** (Monday.com, Linear, Notion, Todoist, Things)
2. **Screenshot the specific interaction** that solves the same problem
3. **Extract the pattern**: What layout, interaction model, or visual affordance makes it work?
4. **Note the delta**: What would we do differently given our constraints?

### Monday.com Board Patterns (extracted)

| Pattern | Monday approach | Agency adaptation |
|---------|----------------|-------------------|
| Status columns | Horizontal scroll, color-coded | Status badges in list row |
| Task detail | Full-width side panel | Fixed 320px side panel |
| New item | Inline at bottom of column | Inline add row with `n` shortcut |
| Color coding | Per-column color | Per-list color dot in sidebar |

## Asking Research Questions

Before building any new UI component, answer:

1. **Who uses this?** Which user role / frequency?
2. **What's the job to be done?** One sentence.
3. **What's the simplest version?** (Start there.)
4. **How will we know it works?** Measurable outcome.

## Storing Patterns in Memory

After discovering a useful pattern, store it so future sessions can retrieve it:

```bash
npx claude-flow@v3alpha memory store \
  --namespace design-patterns \
  --key "board-inline-add" \
  --value "Monday-style inline add row: button shows '+ Add task', click opens text input at bottom of list, Enter confirms, Escape cancels. Keyboard shortcut 'n' triggers from anywhere outside inputs."
```

## Retrieving Patterns

```bash
npx claude-flow@v3alpha memory search \
  --namespace design-patterns \
  --query "inline add row"
```

## Design Token Audit

When updating the visual design, audit tokens against WCAG AA:

```bash
# Quick contrast check (Node.js)
node -e "
const hex = (h) => [parseInt(h.slice(1,3),16), parseInt(h.slice(3,5),16), parseInt(h.slice(5,7),16)];
const lum = ([r,g,b]) => { const c = [r,g,b].map(v => { v/=255; return v<=0.03928?v/12.92:Math.pow((v+0.055)/1.055,2.4); }); return 0.2126*c[0]+0.7152*c[1]+0.0722*c[2]; };
const cr = (a,b) => { const [L1,L2] = [lum(hex(a)),lum(hex(b))].sort((x,y)=>y-x); return (L1+0.05)/(L2+0.05); };
console.log('contrast:', cr('#e5e5e5','#141414').toFixed(2), '(need 4.5 for AA)');
"
```

Expected: `contrast: 11.35 (need 4.5 for AA)` ✓
