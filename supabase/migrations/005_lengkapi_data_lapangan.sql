-- 005: gambar lapangan tenis dan fasilitas pendukung untuk semua lapangan.
-- Aman dijalankan ulang.
alter table public.facilities
  add column if not exists support_amenities text[] not null default '{}';

update public.facilities set image_url = 'assets/images/tenis.jpg'
where category = 'tenis' and image_url is null;

update public.facilities f set support_amenities = v.items
from (values
  ('Lapangan Badminton',      array['Toilet Umum','Tempat duduk pemain','Tempat sampah']),
  ('Lapangan Futsal Outdoor', array['Toilet Umum','Pencahayaan malam','Tempat sampah']),
  ('GOR Pertamina',           array['Toilet Umum','Pos keamanan','Tempat sampah']),
  ('Lapangan Basket Indoor',  array['Toilet Umum','Tempat duduk pemain','Tempat sampah']),
  ('Lapangan Basket Outdoor', array['Toilet Umum','Pencahayaan malam','Tempat sampah']),
  ('Lapangan Tenis ITS',      array['Toilet Umum','Pencahayaan malam','Tempat sampah'])
) as v(name, items)
where f.name = v.name and f.support_amenities = '{}';