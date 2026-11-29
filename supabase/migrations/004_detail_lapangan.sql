-- 004: data untuk screen Detail Lapangan (tab Fasilitas, Peraturan, Ulasan).
-- Jalankan di Supabase Dashboard > SQL Editor SETELAH schema.sql, 002, dan 003.
-- Aman dijalankan ulang (tidak menghapus data yang sudah ada).

-- 1) Fasilitas Pendukung (tab Fasilitas dibagi Utama + Pendukung seperti Figma).
--    Kolom `amenities` yang sudah ada dipakai sebagai "Fasilitas Utama".
alter table public.facilities
  add column if not exists support_amenities text[] not null default '{}';

-- Isi Stadion Utama ITS sesuai desain Figma.
update public.facilities set
  amenities = array[
    'Lapangan sepak bola standar',
    'Trek lari dan area jogging',
    'Tribun penonton',
    'Ruang ganti atlet',
    'Area parkir kendaraan'
  ],
  support_amenities = array[
    'Toilet Umum',
    'Pencahayaan untuk kegiatan malam',
    'Area latihan dan pemanasan',
    'Pos keamanan',
    'Tempat sampah di beberapa titik'
  ],
  rules = array[
    'Gunakan sepatu olahraga yang sesuai (non-marking).',
    'Dilarang membawa makanan dan minuman berwarna ke area lapangan.',
    'Datang 15 menit sebelum jadwal pemesanan.',
    'Menjaga kebersihan dan ketertiban di area fasilitas.',
    'Dilarang merokok di seluruh area olahraga.'
  ]
where name = 'Stadion Utama ITS';

-- 2) Ulasan per lapangan.
create table if not exists public.reviews (
  id           uuid primary key default gen_random_uuid(),
  facility_id  uuid not null references public.facilities(id) on delete cascade,
  user_id      uuid references public.profiles(id) on delete set null,
  author_name  text not null,
  rating       smallint not null check (rating between 1 and 5),
  comment      text not null default '',
  created_at   timestamptz not null default now()
);

create index if not exists reviews_facility_idx
  on public.reviews (facility_id, created_at desc);

alter table public.reviews enable row level security;

-- Semua orang boleh membaca ulasan; menulis hanya untuk ulasan milik sendiri.
drop policy if exists "reviews_read_all"   on public.reviews;
drop policy if exists "reviews_insert_own" on public.reviews;
create policy "reviews_read_all" on public.reviews
  for select using (true);
create policy "reviews_insert_own" on public.reviews
  for insert to authenticated with check (user_id = auth.uid());

grant select on public.reviews to anon, authenticated;
grant insert on public.reviews to authenticated;

-- Contoh ulasan sesuai desain Figma (hanya ditambahkan sekali).
insert into public.reviews (facility_id, author_name, rating, comment, created_at)
select f.id, v.author_name, v.rating, v.comment, now() - v.ago
from public.facilities f
cross join (values
  ('Budi Santoso', 5,
   'Lapangan sangat terawat, rumputnya bagus sekali. Fasilitas ganti pakaian juga bersih. Sangat direkomendasikan untuk main sore hari.',
   interval '2 days'),
  ('Siti Aminah', 4,
   'Pencahayaan di malam hari cukup terang, tapi area parkir agak penuh kalau ada acara barengan. Overall bagus.',
   interval '7 days')
) as v(author_name, rating, comment, ago)
where f.name = 'Stadion Utama ITS'
  and not exists (
    select 1 from public.reviews r
    where r.facility_id = f.id and r.author_name = v.author_name
  );
