-- İNTİZAR4 Üye Yönetimi ve Klan Tablosu ek kurulumu
-- Supabase Dashboard > SQL Editor > New query > Run

alter table public.profiles
  add column if not exists clan_rank text not null default 'Üye',
  add column if not exists game_level integer not null default 1 check (game_level between 1 and 999),
  add column if not exists power bigint not null default 0 check (power >= 0);

create or replace function public.admin_update_member(
  p_id uuid,
  p_username text,
  p_clan_rank text,
  p_game_level integer,
  p_power bigint
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  ) then
    raise exception 'Yönetici yetkisi gerekli';
  end if;

  if p_game_level < 1 or p_game_level > 999 or p_power < 0 then
    raise exception 'Seviye veya güç değeri geçersiz';
  end if;

  update public.profiles
  set username = coalesce(nullif(trim(p_username), ''), username),
      clan_rank = coalesce(nullif(trim(p_clan_rank), ''), 'Üye'),
      game_level = p_game_level,
      power = p_power
  where id = p_id;
end;
$$;

revoke all on function public.admin_update_member(uuid,text,text,integer,bigint) from public;
grant execute on function public.admin_update_member(uuid,text,text,integer,bigint) to authenticated;

