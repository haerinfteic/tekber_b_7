-- 004: tabel kategori cabang olahraga (dipakai Landing Page: pencarian + Cabang Populer).
-- `slug` sama dengan nilai kolom facilities.category. Aman dijalankan ulang.
create table if not exists public.sport_categories (
  id          uuid primary key default gen_random_uuid(),
  slug        text unique not null,
  name        text not null,
  icon_asset  text,
  is_popular  boolean not null default false,
  sort_order  integer not null default 0
);

alter table public.sport_categories enable row level security;
drop policy if exists "sport_categories_read_all" on public.sport_categories;
create policy "sport_categories_read_all" on public.sport_categories
  for select using (true);

insert into public.sport_categories (slug, name, icon_asset, is_popular, sort_order) values
  ('badminton','Badminton','assets/icons/badminton.png', true,  1),
  ('futsal',   'Futsal',   'assets/icons/football.png',  true,  2),
  ('basket',   'Basket',   'assets/icons/basket.png',    true,  3),
  ('tenis',    'Tenis',    'assets/icons/tennis.png',    true,  4),
  ('voli',     'Voli',     'assets/icons/voli.png',      true,  5),
  ('atletik',  'Atletik',  null,                         false, 6)
on conflict (slug) do nothing;
