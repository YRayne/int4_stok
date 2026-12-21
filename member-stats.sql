-- İNTİZAR4 üye oyun istatistikleri
-- Supabase SQL Editor > New query > Run

alter table public.profiles
  add column if not exists skill_ticket_count bigint not null default 0 check (skill_ticket_count >= 0),
  add column if not exists skill_level integer not null default 1 check (skill_level >= 0),
  add column if not exists mount_key_count bigint not null default 0 check (mount_key_count >= 0),
  add column if not exists mount_merge_count bigint not null default 0 check (mount_merge_count >= 0),
  add column if not exists eggshell_count bigint not null default 0 check (eggshell_count >= 0),
  add column if not exists egg_merge_count bigint not null default 0 check (egg_merge_count >= 0),
  add column if not exists egg_summon_chance numeric(7,3) not null default 0 check (egg_summon_chance between 0 and 100),
  add column if not exists skill_summon_cost numeric(18,2) not null default 0 check (skill_summon_cost >= 0),
  add column if not exists mount_summon_cost numeric(18,2) not null default 0 check (mount_summon_cost >= 0),
  add column if not exists mount_summon_chance numeric(7,3) not null default 0 check (mount_summon_chance between 0 and 100);

create or replace function public.admin_update_member_stats(
  p_id uuid,
  p_username text,
  p_clan_rank text,
  p_skill_ticket_count bigint,
  p_skill_level integer,
  p_mount_key_count bigint,
  p_mount_merge_count bigint,
  p_eggshell_count bigint,
  p_egg_merge_count bigint,
  p_egg_summon_chance numeric,
  p_skill_summon_cost numeric,
  p_mount_summon_cost numeric,
  p_mount_summon_chance numeric
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (select 1 from public.profiles where id = auth.uid() and role = 'admin') then
    raise exception 'Yönetici yetkisi gerekli';
  end if;
  if p_skill_ticket_count < 0 or p_skill_level < 0 or p_mount_key_count < 0
     or p_mount_merge_count < 0 or p_eggshell_count < 0 or p_egg_merge_count < 0
     or p_egg_summon_chance < 0 or p_egg_summon_chance > 100
     or p_skill_summon_cost < 0 or p_mount_summon_cost < 0
     or p_mount_summon_chance < 0 or p_mount_summon_chance > 100 then
    raise exception 'Girilen değerlerden biri geçersiz';
  end if;
  update public.profiles
  set username = coalesce(nullif(trim(p_username), ''), username),
      clan_rank = coalesce(nullif(trim(p_clan_rank), ''), 'Üye'),
      skill_ticket_count = p_skill_ticket_count,
      skill_level = p_skill_level,
      mount_key_count = p_mount_key_count,
      mount_merge_count = p_mount_merge_count,
      eggshell_count = p_eggshell_count,
      egg_merge_count = p_egg_merge_count,
      egg_summon_chance = p_egg_summon_chance,
      skill_summon_cost = p_skill_summon_cost,
      mount_summon_cost = p_mount_summon_cost,
      mount_summon_chance = p_mount_summon_chance
  where id = p_id;
end;
$$;

revoke all on function public.admin_update_member_stats(uuid,text,text,bigint,integer,bigint,bigint,bigint,bigint,numeric,numeric,numeric,numeric) from public;
grant execute on function public.admin_update_member_stats(uuid,text,text,bigint,integer,bigint,bigint,bigint,bigint,numeric,numeric,numeric,numeric) to authenticated;
