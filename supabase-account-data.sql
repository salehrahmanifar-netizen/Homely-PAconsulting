create table if not exists public.account_data (
  user_id uuid primary key references auth.users (id) on delete cascade,
  data jsonb not null default '{}'::jsonb check (jsonb_typeof(data) = 'object'),
  settings jsonb not null default '{}'::jsonb check (jsonb_typeof(settings) = 'object'),
  data_sync_consent_at timestamptz not null,
  updated_at timestamptz not null default now()
);

alter table public.account_data enable row level security;
alter table public.account_data force row level security;

revoke all on table public.account_data from anon, authenticated;
grant select, insert, update, delete on table public.account_data to authenticated;

drop policy if exists "Users can read their own account data" on public.account_data;
create policy "Users can read their own account data"
  on public.account_data for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their own account data" on public.account_data;
create policy "Users can create their own account data"
  on public.account_data for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own account data" on public.account_data;
create policy "Users can update their own account data"
  on public.account_data for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete their own account data" on public.account_data;
create policy "Users can delete their own account data"
  on public.account_data for delete to authenticated
  using ((select auth.uid()) = user_id);
