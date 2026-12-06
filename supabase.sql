-- ميزانيتي: انسخ هالملف كله والصقه في Supabase > SQL Editor > Run
-- كل مستخدم إله صف واحد فيه كل بياناته، وما حدا يقدر يقرأ أو يعدّل صف غيره.

create table if not exists public.user_data (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.user_data enable row level security;

-- يفتح الجدول للتطبيق بس للمستخدم المسجّل دخوله (حتى لو "Grant API access" كان مطفي وقت إنشاء المشروع)
grant select, insert, update, delete on public.user_data to authenticated;
revoke all on public.user_data from anon;

drop policy if exists "read own"   on public.user_data;
drop policy if exists "insert own" on public.user_data;
drop policy if exists "update own" on public.user_data;
drop policy if exists "delete own" on public.user_data;

create policy "read own"   on public.user_data for select using (auth.uid() = user_id);
create policy "insert own" on public.user_data for insert with check (auth.uid() = user_id);
create policy "update own" on public.user_data for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "delete own" on public.user_data for delete using (auth.uid() = user_id);
