create table public.profiles (
  id bigint generated always as identity primary key,
  name text not null unique check (name = btrim(name) and char_length(name) between 1 and 20),
  created_at timestamptz not null default now()
);

create table public.recipes (
  id bigint generated always as identity primary key,
  profile_id bigint not null references public.profiles (id),
  title text not null check (char_length(title) between 1 and 60),
  summary text check (char_length(summary) <= 200),
  minutes integer check (minutes between 1 and 600),
  ingredients jsonb not null check (jsonb_typeof(ingredients) = 'array' and octet_length(ingredients::text) <= 20000),
  missing_ingredients jsonb not null default '[]' check (jsonb_typeof(missing_ingredients) = 'array' and octet_length(missing_ingredients::text) <= 20000),
  steps jsonb not null check (jsonb_typeof(steps) = 'array' and octet_length(steps::text) <= 20000),
  created_at timestamptz not null default now()
);

create index recipes_profile_id_created_at_idx on public.recipes (profile_id, created_at desc);

-- 누구나 읽기·저장만. 고치기·지우기는 권한도 정책도 주지 않는다.
alter table public.profiles enable row level security;
alter table public.recipes enable row level security;

revoke all on public.profiles, public.recipes from anon, authenticated, public;
grant select on public.profiles, public.recipes to anon;
grant insert (name) on public.profiles to anon;
grant insert (profile_id, title, summary, minutes, ingredients, missing_ingredients, steps) on public.recipes to anon;

create policy "누구나 프로필 읽기" on public.profiles for select to anon using (true);
create policy "누구나 프로필 만들기" on public.profiles for insert to anon with check (true);
create policy "누구나 레시피 읽기" on public.recipes for select to anon using (true);
create policy "누구나 레시피 저장" on public.recipes for insert to anon with check (true);
