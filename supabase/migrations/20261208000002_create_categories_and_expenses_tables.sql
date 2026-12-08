-- Predefined and user-defined expense categories.
create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade default auth.uid(),
  name text not null check (char_length(trim(name)) > 0),
  is_predefined boolean not null default false,
  sort_order integer not null default 100,
  created_at timestamptz not null default now()
);

alter table public.categories enable row level security;

grant select, insert, update, delete on table public.categories to authenticated;

create policy "Users can view predefined and own categories"
  on public.categories
  for select
  using (user_id is null or auth.uid() = user_id);

create policy "Users can insert their own categories"
  on public.categories
  for insert
  with check (auth.uid() = user_id and is_predefined = false);

create policy "Users can update their own categories"
  on public.categories
  for update
  using (auth.uid() = user_id and is_predefined = false)
  with check (auth.uid() = user_id and is_predefined = false);

create policy "Users can delete their own categories"
  on public.categories
  for delete
  using (auth.uid() = user_id and is_predefined = false);

insert into public.categories (id, user_id, name, is_predefined, sort_order)
values
  ('00000000-0000-0000-0000-000000000001', null, 'Alimentation', true, 1),
  ('00000000-0000-0000-0000-000000000002', null, 'Transport', true, 2),
  ('00000000-0000-0000-0000-000000000003', null, 'Sorties', true, 3),
  ('00000000-0000-0000-0000-000000000004', null, 'Études', true, 4),
  ('00000000-0000-0000-0000-000000000005', null, 'Santé', true, 5),
  ('00000000-0000-0000-0000-000000000006', null, 'Autre', true, 6)
on conflict (id) do nothing;

-- Daily expenses per user in integer MGA.
create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  category_id uuid references public.categories(id) on delete set null,
  category_name text not null,
  amount_mga bigint not null check (amount_mga > 0),
  expense_date date not null,
  note text,
  created_at timestamptz not null default now()
);

create index if not exists expenses_user_date_idx
  on public.expenses (user_id, expense_date desc);

alter table public.expenses enable row level security;

grant select, insert, update, delete on table public.expenses to authenticated;

create policy "Users can view their own expenses"
  on public.expenses
  for select
  using (auth.uid() = user_id);

create policy "Users can insert their own expenses"
  on public.expenses
  for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own expenses"
  on public.expenses
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users can delete their own expenses"
  on public.expenses
  for delete
  using (auth.uid() = user_id);
