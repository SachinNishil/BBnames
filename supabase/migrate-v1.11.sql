-- Name Swipe v1.11. Run once in Supabase: SQL Editor > New query > paste > Run.
-- Adds the Finalists module: ten slots for boys and ten for girls, each holding
-- a chosen name, which side of the full name it sits on, and both name fields.
-- Safe to run whether or not an earlier finalists table exists.

create table if not exists finalists (
  slot       int not null,
  gender     text not null default 'boy',
  name_id    text,
  role       text not null default 'first',
  first_name text,
  last_name  text,
  updated_at timestamptz default now()
);

alter table finalists add column if not exists gender text;
alter table finalists add column if not exists role   text;
update finalists set gender = 'boy'   where gender is null;
update finalists set role   = 'first' where role   is null;
alter table finalists alter column gender set not null;
alter table finalists alter column role   set not null;

alter table finalists drop constraint if exists finalists_pkey;
alter table finalists add primary key (gender, slot);

alter table finalists drop constraint if exists finalists_slot_check;
alter table finalists add constraint finalists_slot_check check (slot between 1 and 10);
alter table finalists drop constraint if exists finalists_gender_check;
alter table finalists add constraint finalists_gender_check check (gender in ('boy','girl'));
alter table finalists drop constraint if exists finalists_role_check;
alter table finalists add constraint finalists_role_check check (role in ('first','last'));

grant select, insert, update, delete on table finalists to anon, authenticated;
alter table finalists enable row level security;
drop policy if exists open_finalists on finalists;
create policy open_finalists on finalists for all using (true) with check (true);

do $$ begin
  alter publication supabase_realtime add table finalists;
exception when duplicate_object then null;
end $$;
