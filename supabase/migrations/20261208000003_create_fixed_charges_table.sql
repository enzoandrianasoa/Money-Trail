-- Monthly recurring fixed charges ("Charges fixes") per user in integer MGA.
create table if not exists public.fixed_charges (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  label text not null check (char_length(trim(label)) > 0),
  amount_mga bigint not null check (amount_mga > 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists fixed_charges_user_idx
  on public.fixed_charges (user_id, created_at asc);

alter table public.fixed_charges enable row level security;

grant select, insert, update, delete on table public.fixed_charges to authenticated;

create policy "Users can view their own fixed charges"
  on public.fixed_charges
  for select
  using (auth.uid() = user_id);

create policy "Users can insert their own fixed charges"
  on public.fixed_charges
  for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own fixed charges"
  on public.fixed_charges
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users can delete their own fixed charges"
  on public.fixed_charges
  for delete
  using (auth.uid() = user_id);
