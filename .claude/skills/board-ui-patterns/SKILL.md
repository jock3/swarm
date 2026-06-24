---
name: board-ui-patterns
description: |
  Monday.com-inspired board and kanban UI patterns: status columns, task cards,
  detail panels, and keyboard navigation — extracted from the Agency todo app.
---

# Board UI Patterns

Patterns for building Monday.com-style board UIs: multi-view task management
with sidebar navigation, task list, and slide-in detail panel.

## Three-Panel Layout

```
┌──────────┬────────────────────────┬──────────────────┐
│ Sidebar  │ Task List              │ Detail Panel     │
│ 224px    │ flex-1                 │ 320–400px        │
│ nav/views│ filtered task rows     │ slides in on sel │
└──────────┴────────────────────────┴──────────────────┘
```

```tsx
<div className="flex h-screen bg-[#141414] overflow-hidden">
  <Sidebar />
  <main className="flex flex-1 min-w-0 overflow-hidden">
    <TaskList />                  {/* flex-1, scrollable */}
    {selectedTask && <TaskDetail />}  {/* fixed width, slides in */}
  </main>
</div>
```

## View Switcher

Views are either built-in (`today`, `all`, `completed`) or user list IDs.

```typescript
export type View = 'today' | 'all' | 'completed' | string; // string = list UUID

function filterTasks(tasks: Task[], view: View, today: string): Task[] {
  switch (view) {
    case 'today':
      return tasks.filter(
        t => t.status !== 'klar' && t.due_date !== null && t.due_date <= today
      );
    case 'all':
      return tasks.filter(t => t.status !== 'klar' && t.status !== 'avbruten');
    case 'completed':
      return tasks.filter(t => t.status === 'klar');
    default:
      return tasks.filter(t => t.list_id === view);
  }
}
```

## Keyboard Navigation

```typescript
useEffect(() => {
  const handler = (e: KeyboardEvent) => {
    const inInput = ['INPUT', 'TEXTAREA', 'SELECT'].includes(
      (e.target as HTMLElement).tagName
    );
    if (e.key === 'n' && !inInput) {
      e.preventDefault();
      document.dispatchEvent(new CustomEvent('board:new-task'));
    }
    if (e.key === 'Escape') setSelectedId(null);
  };
  document.addEventListener('keydown', handler);
  return () => document.removeEventListener('keydown', handler);
}, []);
```

Key bindings:
| Key | Action |
|-----|--------|
| `n` | New task (when not in input) |
| `Escape` | Close detail panel / dismiss |
| `Enter` | Confirm inline edit |

## Inline Add Row

```tsx
function AddTask({ onAdd }: { onAdd: (title: string) => void }) {
  const [open, setOpen] = useState(false);
  const [title, setTitle] = useState('');

  const submit = () => {
    if (title.trim()) { onAdd(title.trim()); setTitle(''); setOpen(false); }
  };

  if (!open)
    return (
      <button
        onClick={() => setOpen(true)}
        className="flex items-center gap-2 text-sm text-[#555] hover:text-[#888] px-3 py-2"
      >
        <PlusIcon className="w-4 h-4" /> Add task
      </button>
    );

  return (
    <div className="flex items-center gap-2 px-3 py-1">
      <input
        autoFocus
        value={title}
        onChange={e => setTitle(e.target.value)}
        onKeyDown={e => { if (e.key === 'Enter') submit(); if (e.key === 'Escape') setOpen(false); }}
        onBlur={submit}
        className="flex-1 bg-transparent border-b border-[#444] text-sm text-[#e5e5e5] outline-none py-1"
        placeholder="Task name…"
      />
    </div>
  );
}
```

## Detail Panel

```tsx
function TaskDetail({ task, onClose }: TaskDetailProps) {
  return (
    <aside className="
      w-80 flex-shrink-0 bg-[#1a1a1a] border-l border-[#2a2a2a]
      flex flex-col overflow-y-auto scrollbar-thin
    ">
      <header className="flex items-center justify-between px-4 py-3 border-b border-[#2a2a2a]">
        <span className="text-sm font-medium text-[#e5e5e5]">Details</span>
        <button onClick={onClose} className="p-1 hover:bg-[#2a2a2a] rounded">
          <XIcon className="w-4 h-4 text-[#666]" />
        </button>
      </header>
      <div className="flex-1 p-4 space-y-4">
        {/* editable fields */}
      </div>
    </aside>
  );
}
```

## Status Column (Kanban variant)

```tsx
const STATUS_COLUMNS = ['ej_paborjad', 'pagaende', 'klar'] as const;

function Board({ tasks }: { tasks: Task[] }) {
  const byStatus = Object.fromEntries(
    STATUS_COLUMNS.map(s => [s, tasks.filter(t => t.status === s)])
  );
  return (
    <div className="flex gap-4 p-4 overflow-x-auto">
      {STATUS_COLUMNS.map(status => (
        <div key={status} className="w-72 flex-shrink-0">
          <div className="text-xs font-semibold text-[#888] uppercase mb-2 px-1">{status}</div>
          <div className="space-y-2">
            {byStatus[status].map(t => <TaskCard key={t.id} task={t} />)}
          </div>
        </div>
      ))}
    </div>
  );
}
```

## Optimistic Updates

Always apply optimistic state before the async call:

```typescript
const handleComplete = async (taskId: string, completed: boolean) => {
  const status: Status = completed ? 'klar' : 'ej_paborjad';
  // 1. update local state immediately
  setTasks(prev => prev.map(t => t.id === taskId ? { ...t, status } : t));
  // 2. persist to backend (fire-and-forget; add error recovery if needed)
  await api.completeTask(taskId, completed);
};
```
