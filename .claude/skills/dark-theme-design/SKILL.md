---
name: dark-theme-design
description: |
  Dark-mode design tokens, color palette conventions, and component patterns
  for building polished dark UIs. Extracted from the Agency todo app.
---

# Dark Theme Design

Patterns for consistent, accessible dark-mode UIs using a near-black palette
with warm neutrals and a brand accent.

## Design Tokens

### Base Palette

```css
/* backgrounds */
--bg-base:    #141414;   /* page background */
--bg-surface: #1a1a1a;   /* cards, panels */
--bg-raised:  #222222;   /* modals, dropdowns */
--bg-hover:   #2a2a2a;   /* hover states */
--bg-active:  #333333;   /* pressed/active */

/* text */
--text-primary:   #e5e5e5;   /* headings, labels */
--text-secondary: #a0a0a0;   /* supporting copy */
--text-muted:     #666666;   /* placeholders */
--text-disabled:  #444444;

/* borders */
--border-subtle:  #2a2a2a;
--border-default: #333333;
--border-strong:  #444444;
```

### Brand Accent (Milou)

```typescript
const milou = {
  '100': '#FEE5EA',
  '200': '#FDB0BF',
  '300': '#FB7A94',
  '400': '#F54366',   // light interactive
  '500': '#E60330',   // primary action
  '600': '#C20028',   // hover on primary
  '700': '#931644',
  '800': '#5B173C',
  '900': '#35132B',
};
```

## Tailwind Config

```typescript
// tailwind.config.ts
const config: Config = {
  theme: {
    extend: {
      colors: {
        milou: { /* paste palette above */ },
      },
      fontFamily: {
        sans:   ['Komet', 'system-ui', 'sans-serif'],
        accent: ['Verveine', 'cursive'],
      },
    },
  },
};
```

## Global CSS

```css
/* globals.css */
@layer base {
  * { box-sizing: border-box; }
  body {
    background-color: #141414;
    color: #e5e5e5;
    font-family: 'Komet', system-ui, -apple-system, sans-serif;
  }
}

/* thin custom scrollbars */
@layer utilities {
  .scrollbar-thin {
    scrollbar-width: thin;
    scrollbar-color: #333 transparent;
  }
  .scrollbar-thin::-webkit-scrollbar        { height: 6px; width: 6px; }
  .scrollbar-thin::-webkit-scrollbar-track  { background: transparent; }
  .scrollbar-thin::-webkit-scrollbar-thumb  { background-color: #333; border-radius: 3px; }
}
```

## Component Conventions

### Surface hierarchy

```
page (#141414)  →  panel/sidebar (#1a1a1a)  →  card (#222)  →  dropdown (#2a2a2a)
```

Never skip levels — each step is +1 shade step.

### Interactive states

```tsx
// base → hover → active
<div className="bg-[#1a1a1a] hover:bg-[#222] active:bg-[#2a2a2a] transition-colors" />
```

### Input fields

```tsx
<input className="
  bg-[#1a1a1a] border border-[#333]
  text-[#e5e5e5] placeholder-[#555]
  rounded-md px-3 py-2
  focus:outline-none focus:border-[#555]
  transition-colors
" />
```

### Dividers

```tsx
<hr className="border-[#2a2a2a]" />
```

## Font Loading

```css
@font-face {
  font-family: 'Komet';
  src: url('/fonts/Komet-Regular.otf') format('opentype');
  font-weight: 400;
  font-display: swap;
}
@font-face {
  font-family: 'Verveine';
  src: url('/fonts/Verveine-Regular.ttf') format('truetype');
  font-weight: 400;
  font-display: swap;
}
```

Place font files under `public/fonts/` in the Next.js app.

## Accessibility

- Maintain ≥ 4.5:1 contrast for `--text-primary` on `--bg-base` (passes WCAG AA)
- Use `focus-visible:ring-2 ring-milou-400` for keyboard focus indicators
- Never rely on color alone to convey state; pair with icon or label
