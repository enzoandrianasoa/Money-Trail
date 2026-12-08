-- Monthly budgets per user and calendar cycle (YYYY-MM), stored in integer MGA.
create table if not exists public.budgets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  cycle_month text not null check (cycle_month ~ '^[0-9]{4}-[0-9]{2}$'),
  amount_mga bigint not null check (amount_mga > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, cycle_month)
);

alter table public.budgets enable row level security;

grant select, insert, update, delete on table public.budgets to authenticated;

create policy "Users can view their own budgets"
  on public.budgets
  for select
  using (auth.uid() = user_id);

create policy "Users can insert their own budgets"
  on public.budgets
  for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own budgets"
  on public.budgets
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users can delete their own budgets"
  on public.budgets
  for delete
  using (auth.uid() = user_id);
