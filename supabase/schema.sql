create table public.households (
  id uuid primary key default gen_random_uuid(),
  ref_no text not null unique check (char_length(ref_no) between 1 and 40),
  admission_no text not null default '' check (char_length(admission_no) <= 40),
  address text not null check (char_length(address) between 1 and 500),
  route text not null check (char_length(route) between 1 and 100),
  ownership text not null check (char_length(ownership) between 1 and 20),
  families_count integer not null check (families_count between 1 and 99),
  created_at timestamptz not null default now()
);

create table public.family_members (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  position integer not null,
  full_name text not null check (char_length(full_name) between 1 and 200),
  gender text not null default '',
  age integer check (age between 0 and 150),
  relationship text not null default '',
  mobile text not null default '',
  whatsapp_no text not null default '',
  national_id_no text not null default '',
  status text not null default '',
  occupation text not null default '',
  civil_status text not null default '',
  zakath text not null default '',
  al_year text not null default '',
  professional_qualifications_details text not null default '',
  vocational_course_details text not null default '',
  special_needs text[] not null default '{}',
  school_education text[] not null default '{}',
  professional_qualifications text[] not null default '{}',
  madarasa text[] not null default '{}',
  ulama text[] not null default '{}',
  unique (household_id, position)
);

create index family_members_household_id_idx on public.family_members (household_id);
create index households_created_at_idx on public.households (created_at desc);

create table public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.households enable row level security;
alter table public.family_members enable row level security;
alter table public.admins enable row level security;

revoke all on public.households, public.family_members, public.admins from anon, authenticated;
grant select on public.households, public.family_members to authenticated;

create function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;

revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

create policy "Admins read households" on public.households for select to authenticated using (public.is_admin());
create policy "Admins read family members" on public.family_members for select to authenticated using (public.is_admin());

create function public.text_items(items jsonb)
returns text[]
language sql
immutable
set search_path = ''
as $$
  select coalesce(array(select jsonb_array_elements_text(case when jsonb_typeof(items) = 'array' then items else '[]'::jsonb end)), '{}');
$$;

create function public.submit_household(payload jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  members jsonb := coalesce(payload -> 'family_members', '[]'::jsonb);
  member jsonb;
  member_position integer := 0;
  new_household_id uuid;
begin
  if jsonb_typeof(members) <> 'array' or jsonb_array_length(members) = 0 then
    raise exception 'Please add at least one family member.';
  end if;
  if jsonb_array_length(members) > 50 then
    raise exception 'Too many family members.';
  end if;
  if (select count(*) from jsonb_array_elements(members) m where upper(m ->> 'relationship') = 'HEAD OF FAMILY') <> 1 then
    raise exception 'Please designate exactly one member as Head of Family.';
  end if;

  insert into public.households (ref_no, admission_no, address, route, ownership, families_count)
  values (payload ->> 'ref_no', coalesce(payload ->> 'admission_no', ''), payload ->> 'address', payload ->> 'route', payload ->> 'ownership', (payload ->> 'families_count')::integer)
  returning id into new_household_id;

  for member in select value from jsonb_array_elements(members) loop
    insert into public.family_members (
      household_id, position, full_name, gender, age, relationship, mobile, whatsapp_no, national_id_no, status, occupation, civil_status, zakath, al_year,
      professional_qualifications_details, vocational_course_details, special_needs, school_education, professional_qualifications, madarasa, ulama
    ) values (
      new_household_id,
      member_position,
      member ->> 'full_name',
      coalesce(member ->> 'gender', ''),
      nullif(member ->> 'age', '')::integer,
      coalesce(member ->> 'relationship', ''),
      coalesce(member ->> 'mobile', ''),
      coalesce(member ->> 'whatsapp_no', ''),
      coalesce(member ->> 'national_id_no', ''),
      coalesce(member ->> 'status', ''),
      coalesce(member ->> 'occupation', ''),
      coalesce(member ->> 'civil_status', ''),
      coalesce(member ->> 'zakath', ''),
      coalesce(member ->> 'al_year', ''),
      coalesce(member ->> 'professional_qualifications_details', ''),
      coalesce(member ->> 'vocational_course_details', ''),
      public.text_items(member -> 'special_needs'),
      public.text_items(member -> 'school_education'),
      public.text_items(member -> 'professional_qualifications'),
      public.text_items(member -> 'madarasa'),
      public.text_items(member -> 'ulama')
    );
    member_position := member_position + 1;
  end loop;

  return new_household_id;
end;
$$;

revoke all on function public.submit_household(jsonb) from public;
grant execute on function public.submit_household(jsonb) to anon, authenticated;
revoke all on function public.text_items(jsonb) from public, anon, authenticated;
