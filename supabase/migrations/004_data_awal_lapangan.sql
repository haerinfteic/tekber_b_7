-- 004: data awal lapangan untuk Direktori Fasilitas (jalankan setelah 003).
-- Aman dijalankan ulang; tidak menghapus atau mengubah data yang sudah ada.

alter table public.facilities
  add column if not exists address       text,
  add column if not exists size_text     text,
  add column if not exists capacity_text text,
  add column if not exists lighting_text text,
  add column if not exists review_count  integer not null default 0;

-- Kategori tenis belum punya lapangan setelah 003.
insert into public.facilities
  (name, category, location, address, description, price_per_hour, rating, review_count,
   is_indoor, is_popular, image_url, open_hour, close_hour,
   size_text, capacity_text, lighting_text, amenities, rules)
select
  'Lapangan Tenis ITS', 'tenis', 'ITS Sports Center', 'Kampus ITS Sukolilo, Surabaya',
  'Lapangan tenis outdoor dengan permukaan keras (hard court) dan penerangan malam.',
  60000, 4.3, 38,
  false, false, null, 6, 22,
  '23,8m x 10,9m', '4 Pemain', 'Lampu LED 800 Lux',
  array['Toilet','Parkir'], array['Wajib sepatu tenis','Jaga kebersihan area']
where not exists (select 1 from public.facilities where category = 'tenis');

-- Pengecekan:
-- select category, count(*) from public.facilities group by category order by category;
