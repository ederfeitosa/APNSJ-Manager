-- Base administrativa experimental. Execute apenas em projeto novo.
create table public.apnsj_admins (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.apnsj_admins enable row level security;
create policy own_admin on public.apnsj_admins for select to authenticated using (user_id=auth.uid());
create table public.apnsj_records (id uuid primary key default gen_random_uuid(), module text not null check (module in ('modalidades','equipes','atletas','mensalidades','financeiro','agenda','eventos','patrimonio','tarefas','noticias','parcerias','conquistas','espacos')), values jsonb not null check (jsonb_typeof(values)='array'), created_at timestamptz not null default now());
alter table public.apnsj_records enable row level security;
create policy admins_only on public.apnsj_records for all to authenticated using (exists(select 1 from public.apnsj_admins where user_id=auth.uid())) with check (exists(select 1 from public.apnsj_admins where user_id=auth.uid()));
revoke all on public.apnsj_admins from anon,authenticated;
grant select on public.apnsj_admins to authenticated;
revoke all on public.apnsj_records from anon;
grant select,insert,update,delete on public.apnsj_records to authenticated;
-- Após criar usuário no painel Auth, autorize manualmente pelo SQL Editor:
-- insert into public.apnsj_admins(user_id) values ('UUID_DO_USUARIO');
