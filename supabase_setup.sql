-- HARES PERSONAL GYM 管理システム 初期設定SQL
create table if not exists trainers (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz default now()
);
create table if not exists payments (
  id text primary key,
  trainer_id text,
  month text,
  data jsonb not null,
  updated_at timestamptz default now()
);
create table if not exists clients (
  id text primary key,
  trainer_id text,
  data jsonb not null,
  updated_at timestamptz default now()
);
create table if not exists point_adjust (
  id text primary key,
  trainer_id text,
  month text,
  data jsonb not null,
  updated_at timestamptz default now()
);
create table if not exists audit_log (
  id text primary key,
  at timestamptz,
  data jsonb not null
);
create table if not exists app_settings (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz default now()
);
alter table trainers enable row level security;
alter table payments enable row level security;
alter table clients enable row level security;
alter table point_adjust enable row level security;
alter table audit_log enable row level security;
alter table app_settings enable row level security;
do $$
declare t text;
begin
  foreach t in array array['trainers','payments','clients','point_adjust','audit_log','app_settings'] loop
    execute format('drop policy if exists hares_all on %I', t);
    execute format('create policy hares_all on %I for all to authenticated using (true) with check (true)', t);
  end loop;
end $$;
alter publication supabase_realtime add table trainers, payments, clients, point_adjust, audit_log, app_settings;

-- ログイン済みユーザーへのテーブル操作権限（RLSによる保護は引き続き有効）
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
alter default privileges in schema public
  grant select, insert, update, delete on tables to authenticated;
