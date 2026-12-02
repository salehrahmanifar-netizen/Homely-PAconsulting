create table if not exists public.account_data (
  user_id uuid primary key references auth.users (id) on delete cascade,
  -- The JSON object contains the app's tasks, points, completion progress,
  -- unlocked badges, streaks, survey/help data, and other user-owned state.
  data jsonb not null default '{}'::jsonb check (jsonb_typeof(data) = 'object'),
  settings jsonb not null default '{}'::jsonb check (jsonb_typeof(settings) = 'object'),
  data_sync_consent_at timestamptz not null,
  updated_at timestamptz not null default now()
);

comment on table public.account_data is
  'One private JSONB app-data row per Supabase Auth user. RLS policies restrict all access to auth.uid().';

alter table public.account_data enable row level security;
alter table public.account_data force row level security;

revoke all on table public.account_data from anon, authenticated;
grant select, insert, update on table public.account_data to authenticated;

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
