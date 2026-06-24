---
name: tailwind-component-patterns
description: |
  Reusable Tailwind CSS component conventions: layout shells, sidebar nav,
  badges, buttons, and list items — based on the Agency dark-theme todo app.
---

# Tailwind Component Patterns

Conventions for building consistent, composable components in a Next.js
dark-theme app with Tailwind CSS.

## Layout Shell

```tsx
// Full-viewport split layout (sidebar + main)
export default function AppShell({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex h-screen bg-[#141414] overflow-hidden">
      {children}
    </div>
  );
}
```

## Sidebar

```tsx
// Fixed-width sidebar with overflow scroll
<aside className="
  w-56 flex-shrink-0
  bg-[#1a1a1a] border-r border-[#2a2a2a]
  flex flex-col overflow-y-auto scrollbar-thin
">
  {/* nav items */}
</aside>
```

### Nav Item

```tsx
type NavItemProps = {
  label: string;
  active?: boolean;
  onClick: () => void;
};

function NavItem({ label, active, onClick }: NavItemProps) {
  return (
    <button
      onClick={onClick}
      className={`
        w-full text-left px-3 py-1.5 rounded-md text-sm transition-colors
        ${
          active
            ? 'bg-[#2a2a2a] text-[#e5e5e5]'
            : 'text-[#a0a0a0] hover:bg-[#222] hover:text-[#e5e5e5]'
        }
      `}
    >
      {label}
    </button>
  );
}
```

## Badges

### Status Badge

```tsx
const STATUS_STYLES: Record<string, string> = {
  ej_paborjad: 'bg-[#222] text-[#888] border border-[#333]',
  pagaende:    'bg-blue-900/30 text-blue-300 border border-blue-800',
  klar:        'bg-green-900/30 text-green-300 border border-green-800',
  avbruten:    'bg-[#222] text-[#555] border border-[#333]',
};

function StatusBadge({ status }: { status: string }) {
  return (
    <span className={`inline-flex items-center px-2 py-0.5 rounded text-xs font-medium ${STATUS_STYLES[status]}`}>
      {status}
    </span>
  );
}
```

### Priority Badge

```tsx
const PRIORITY_STYLES: Record<string, string> = {
  high:   'text-red-400',
  medium: 'text-yellow-400',
  low:    'text-blue-400',
  none:   'text-[#555]',
};

function PriorityBadge({ priority }: { priority: string }) {
  return (
    <span className={`text-xs font-medium ${PRIORITY_STYLES[priority] ?? PRIORITY_STYLES.none}`}>
      {priority}
    </span>
  );
}
```

## Buttons

```tsx
// Primary (brand accent)
<button className="
  bg-milou-500 hover:bg-milou-600 text-white
  px-4 py-2 rounded-md text-sm font-medium
  transition-colors focus-visible:ring-2 focus-visible:ring-milou-400
">
  Save
</button>

// Ghost
<button className="
  bg-transparent hover:bg-[#2a2a2a] text-[#a0a0a0] hover:text-[#e5e5e5]
  px-3 py-1.5 rounded-md text-sm
  transition-colors
">
  Cancel
</button>

// Icon
<button className="
  p-1.5 rounded hover:bg-[#2a2a2a] text-[#666] hover:text-[#e5e5e5]
  transition-colors
" aria-label="Delete">
  <TrashIcon className="w-4 h-4" />
</button>
```

## List Item (Task Row)

```tsx
function TaskItem({ task, selected, onSelect }: TaskItemProps) {
  return (
    <div
      role="button"
      onClick={onSelect}
      className={`
        group flex items-center gap-3 px-3 py-2 rounded-md cursor-pointer
        transition-colors select-none
        ${
          selected
            ? 'bg-[#2a2a2a]'
            : 'hover:bg-[#1e1e1e]'
        }
      `}
    >
      {/* checkbox, title, badges */}
    </div>
  );
}
```

## Input with Keyboard Shortcut Hint

```tsx
<div className="relative">
  <input
    className="
      w-full bg-[#1a1a1a] border border-[#333] rounded-md
      px-3 py-2 text-sm text-[#e5e5e5] placeholder-[#555]
      focus:outline-none focus:border-[#555]
    "
    placeholder="Search…"
  />
  <kbd className="absolute right-2 top-1/2 -translate-y-1/2 text-xs text-[#555]">/</kbd>
</div>
```

## Patterns to Avoid

- Don't use `dark:` variants — the entire app is dark; avoid the overhead
- Don't hardcode `text-white`; prefer `text-[#e5e5e5]` for softer contrast
- Don't use Tailwind `ring` for dividers; use `border` with `border-[#2a2a2a]`
