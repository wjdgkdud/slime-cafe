create table if not exists public.reservations (
  id bigint generated always as identity primary key,
  name text not null check (char_length(trim(name)) between 1 and 30),
  phone text not null unique check (phone ~ '^01[0-9]{8,9}$'),
  created_at timestamptz not null default now(),
  done boolean not null default false,
  archived boolean not null default false
);

alter table public.reservations enable row level security;

-- 예약자는 목록 조회/수정 권한이 없고 RPC 함수로만 신청할 수 있습니다.
drop policy if exists "admins read reservations" on public.reservations;
drop policy if exists "admins update reservations" on public.reservations;
create policy "admins read reservations"
  on public.reservations for select to authenticated using (true);
create policy "admins update reservations"
  on public.reservations for update to authenticated using (true) with check (true);

revoke all on public.reservations from anon, authenticated;
grant select, update on public.reservations to authenticated;
grant usage, select on sequence public.reservations_id_seq to authenticated;

create or replace function public.submit_reservation(p_name text, p_phone text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  normalized_phone text;
begin
  normalized_phone := regexp_replace(coalesce(p_phone, ''), '[^0-9]', '', 'g');
  if char_length(trim(coalesce(p_name, ''))) not between 1 and 30
     or normalized_phone !~ '^01[0-9]{8,9}$' then
    return jsonb_build_object('ok', false, 'message', '이름 또는 전화번호 형식이 올바르지 않습니다.');
  end if;
  insert into public.reservations(name, phone)
  values (trim(p_name), normalized_phone);
  return jsonb_build_object('ok', true, 'message', '예약 신청이 접수되었습니다.');
exception
  when unique_violation then
    return jsonb_build_object('ok', false, 'message', '이미 신청된 전화번호입니다.');
end;
$$;

revoke all on function public.submit_reservation(text, text) from public;
grant execute on function public.submit_reservation(text, text) to anon, authenticated;

-- Supabase Realtime에 예약 테이블을 추가합니다.
do $$
begin
  alter publication supabase_realtime add table public.reservations;
exception
  when duplicate_object then null;
end
$$;
