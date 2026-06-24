---
name: nextjs-supabase
description: |
  Next.js App Router + Supabase integration patterns: client setup, typed
  API helpers, auth middleware, and real-time subscriptions.
---

# Next.js + Supabase

Patterns for integrating Next.js 14+ App Router with Supabase — covering
the browser client, typed API helpers, auth middleware, and RLS.

## Setup

```bash
npm install @supabase/supabase-js @supabase/ssr
```

```bash
# .env.local
NEXT_PUBLIC_SUPABASE_URL=https://xxxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJ...
```

## Browser Client (singleton)

```typescript
// src/lib/supabase.ts
import { createBrowserClient } from '@supabase/ssr';

export const supabase = createBrowserClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
);
```

## Typed API Helpers

Wrap Supabase calls in small helpers so components stay clean:

```typescript
// src/lib/api/tasks.ts
import { supabase } from '@/lib/supabase';
import type { TodoTask } from '@/lib/types';

export async function getAllTasks(): Promise<TodoTask[]> {
  const { data, error } = await supabase
    .from('todo_tasks')
    .select('*')
    .order('created_at', { ascending: false });
  if (error) throw error;
  return data ?? [];
}

export async function createTask(
  payload: Pick<TodoTask, 'title' | 'list_id' | 'priority' | 'due_date'>
): Promise<TodoTask> {
  const { data, error } = await supabase
    .from('todo_tasks')
    .insert(payload)
    .select()
    .single();
  if (error) throw error;
  return data;
}

export async function updateTask(
  id: string,
  updates: Partial<TodoTask>
): Promise<void> {
  const { error } = await supabase
    .from('todo_tasks')
    .update(updates)
    .eq('id', id);
  if (error) throw error;
}

export async function deleteTask(id: string): Promise<void> {
  const { error } = await supabase
    .from('todo_tasks')
    .delete()
    .eq('id', id);
  if (error) throw error;
}
```

## Shared Types

```typescript
// src/lib/types.ts
export type TodoStatus = 'ej_paborjad' | 'pagaende' | 'klar' | 'avbruten';
export type Priority   = 'high' | 'medium' | 'low' | 'none';

export interface TodoList {
  id:         string;
  name:       string;
  color:      string;
  created_at: string;
}

export interface TodoTask {
  id:           string;
  title:        string;
  description:  string | null;
  status:       TodoStatus;
  priority:     Priority;
  list_id:      string | null;
  due_date:     string | null;
  completed_at: string | null;
  created_at:   string;
  sort_order:   number;
}

export interface TodoSubtask {
  id:        string;
  task_id:   string;
  title:     string;
  completed: boolean;
}
```

## Auth Middleware

```typescript
// src/middleware.ts
import { createServerClient } from '@supabase/ssr';
import { NextResponse, type NextRequest } from 'next/server';

export async function middleware(request: NextRequest) {
  let response = NextResponse.next({ request });

  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll: () => request.cookies.getAll(),
        setAll: (pairs) =>
          pairs.forEach(({ name, value, options }) =>
            response.cookies.set(name, value, options)
          ),
      },
    }
  );

  const { data: { user } } = await supabase.auth.getUser();

  if (!user && !request.nextUrl.pathname.startsWith('/login')) {
    return NextResponse.redirect(new URL('/login', request.url));
  }

  return response;
}

export const config = {
  matcher: ['/((?!_next/static|_next/image|favicon.ico).*)'],
};
```

## Parallel Data Fetching

Fetch independent resources concurrently:

```typescript
const [lists, tasks] = await Promise.all([
  getLists(),
  getAllTasks(),
]);
```

## RLS Policy Pattern

```sql
-- Enable RLS
alter table todo_tasks enable row level security;

-- Users can only read/write their own rows
create policy "owner access" on todo_tasks
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
```

## Next.js App Router Layout

```typescript
// app/layout.tsx
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className="bg-[#141414] text-[#e5e5e5]">{children}</body>
    </html>
  );
}
```

## Common Pitfalls

- Use `createBrowserClient` in Client Components, `createServerClient` in Server Components / middleware
- Never import the browser client in a Server Component — it will break during build
- Always `await supabase.auth.getUser()` in middleware (not `getSession`) to avoid JWT spoofing
- Set `sort_order` on insert so drag-and-drop reordering doesn't require a full refetch
