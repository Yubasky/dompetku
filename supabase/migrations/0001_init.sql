-- =============================================================
-- DompetKu — Migrasi 0001_init.sql (Skema Bahasa Indonesia)
-- Jalankan file ini SEKALI di Supabase SQL Editor
-- =============================================================

-- ===================== EKSTENSI =====================
create extension if not exists "pgcrypto";

-- ===================== 1. TABEL profil =====================
create table if not exists public.profil (
  id uuid primary key references auth.users(id) on delete cascade,
  nama_lengkap text,
  anggaran_bulanan numeric(14,2) not null default 0
    check (anggaran_bulanan >= 0),
  dibuat_pada timestamptz not null default now()
);

alter table public.profil enable row level security;

-- Kebijakan RLS tabel profil
create policy "profil_pilih_sendiri"
  on public.profil for select
  using (id = (select auth.uid()));

create policy "profil_ubah_sendiri"
  on public.profil for update
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- ===================== 2. TABEL dompet =====================
create table if not exists public.dompet (
  id uuid primary key default gen_random_uuid(),
  pengguna_id uuid not null references auth.users(id) on delete cascade,
  nama text not null,
  saldo numeric(14,2) not null default 0,
  nama_ikon text not null default 'wallet',
  dibuat_pada timestamptz not null default now(),
  unique (pengguna_id, nama)
);

alter table public.dompet enable row level security;

-- Kebijakan RLS tabel dompet
create policy "dompet_pilih_sendiri"
  on public.dompet for select
  using (pengguna_id = (select auth.uid()));

create policy "dompet_tambah_sendiri"
  on public.dompet for insert
  with check (pengguna_id = (select auth.uid()));

create policy "dompet_ubah_sendiri"
  on public.dompet for update
  using (pengguna_id = (select auth.uid()))
  with check (pengguna_id = (select auth.uid()));

create policy "dompet_hapus_sendiri"
  on public.dompet for delete
  using (pengguna_id = (select auth.uid()));

-- Proteksi kolom saldo: tolak perubahan saldo langsung dari client
-- Pendekatan: trigger BEFORE UPDATE yang menolak jika saldo berubah,
-- kecuali flag transaksional internal diset oleh fungsi trigger transaksi.
create or replace function public.lindungi_saldo_dompet()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if current_setting('app.lewati_proteksi_saldo', true) = 'true' then
    return new;
  end if;

  if new.saldo is distinct from old.saldo then
    raise exception 'Saldo dompet tidak boleh diubah secara manual. Saldo diperbarui otomatis melalui transaksi.';
  end if;

  return new;
end;
$$;

create trigger trg_lindungi_saldo_dompet
  before update on public.dompet
  for each row
  execute function public.lindungi_saldo_dompet();

-- ===================== 3. TABEL kategori =====================
create table if not exists public.kategori (
  id uuid primary key default gen_random_uuid(),
  pengguna_id uuid references auth.users(id) on delete cascade,
  nama text not null,
  tipe text not null check (tipe in ('pemasukan', 'pengeluaran')),
  nama_ikon text not null,
  kode_warna text not null check (kode_warna ~ '^#[0-9A-Fa-f]{6}$'),
  dibuat_pada timestamptz not null default now()
);

-- Index unik untuk kategori bawaan sistem (pengguna_id IS NULL)
create unique index if not exists idx_kategori_sistem
  on public.kategori (lower(nama), tipe)
  where pengguna_id is null;

-- Index unik untuk kategori milik pengguna
create unique index if not exists idx_kategori_pengguna
  on public.kategori (pengguna_id, lower(nama), tipe)
  where pengguna_id is not null;

alter table public.kategori enable row level security;

-- Kebijakan RLS tabel kategori
create policy "kategori_pilih"
  on public.kategori for select
  using (pengguna_id is null or pengguna_id = (select auth.uid()));

create policy "kategori_tambah_sendiri"
  on public.kategori for insert
  with check (pengguna_id = (select auth.uid()));

create policy "kategori_ubah_sendiri"
  on public.kategori for update
  using (pengguna_id = (select auth.uid()))
  with check (pengguna_id = (select auth.uid()));

create policy "kategori_hapus_sendiri"
  on public.kategori for delete
  using (pengguna_id = (select auth.uid()));

-- ===================== 4. TABEL transaksi =====================
create table if not exists public.transaksi (
  id uuid primary key default gen_random_uuid(),
  pengguna_id uuid not null references auth.users(id) on delete cascade,
  dompet_id uuid not null references public.dompet(id) on delete cascade,
  kategori_id uuid not null references public.kategori(id) on delete restrict,
  tipe text not null check (tipe in ('pemasukan', 'pengeluaran')),
  jumlah numeric(14,2) not null check (jumlah > 0),
  catatan text,
  tanggal_transaksi date not null default current_date,
  dibuat_pada timestamptz not null default now(),
  diperbarui_pada timestamptz not null default now()
);

-- Index untuk performa kueri
create index if not exists idx_transaksi_pengguna_tanggal
  on public.transaksi (pengguna_id, tanggal_transaksi desc);

create index if not exists idx_transaksi_pengguna_kategori
  on public.transaksi (pengguna_id, kategori_id);

create index if not exists idx_transaksi_dompet
  on public.transaksi (dompet_id);

alter table public.transaksi enable row level security;

-- Kebijakan RLS tabel transaksi
create policy "transaksi_pilih_sendiri"
  on public.transaksi for select
  using (pengguna_id = (select auth.uid()));

create policy "transaksi_tambah_sendiri"
  on public.transaksi for insert
  with check (pengguna_id = (select auth.uid()));

create policy "transaksi_ubah_sendiri"
  on public.transaksi for update
  using (pengguna_id = (select auth.uid()))
  with check (pengguna_id = (select auth.uid()));

create policy "transaksi_hapus_sendiri"
  on public.transaksi for delete
  using (pengguna_id = (select auth.uid()));

-- ===================== 5. TRIGGER: atur_diperbarui_pada =====================
create or replace function public.atur_diperbarui_pada()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.diperbarui_pada = now();
  return new;
end;
$$;

create trigger trg_atur_diperbarui_pada
  before update on public.transaksi
  for each row
  execute function public.atur_diperbarui_pada();

-- ===================== 6. TRIGGER: validasi_transaksi =====================
create or replace function public.validasi_transaksi()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  v_pemilik_dompet uuid;
  v_pemilik_kategori uuid;
  v_tipe_kategori text;
begin
  -- Cek dompet milik pengguna yang sama
  select pengguna_id into v_pemilik_dompet
    from public.dompet where id = new.dompet_id;

  if v_pemilik_dompet is null then
    raise exception 'Dompet tidak ditemukan.';
  end if;

  if v_pemilik_dompet <> new.pengguna_id then
    raise exception 'Dompet bukan milik pengguna ini.';
  end if;

  -- Cek kategori milik pengguna atau kategori bawaan sistem
  select pengguna_id, tipe into v_pemilik_kategori, v_tipe_kategori
    from public.kategori where id = new.kategori_id;

  if v_tipe_kategori is null then
    raise exception 'Kategori tidak ditemukan.';
  end if;

  if v_pemilik_kategori is not null and v_pemilik_kategori <> new.pengguna_id then
    raise exception 'Kategori bukan milik pengguna ini.';
  end if;

  -- Cek konsistensi tipe transaksi dengan tipe kategori
  if new.tipe <> v_tipe_kategori then
    raise exception 'Tipe transaksi (%) tidak sesuai dengan tipe kategori (%).', new.tipe, v_tipe_kategori;
  end if;

  return new;
end;
$$;

create trigger trg_validasi_transaksi
  before insert or update on public.transaksi
  for each row
  execute function public.validasi_transaksi();

-- ===================== 7. TRIGGER: sinkronkan_saldo_dompet =====================
-- Fungsi helper untuk menerapkan atau membatalkan efek saldo dompet secara atomik
create or replace function public.terapkan_efek_saldo(
  p_dompet_id uuid,
  p_tipe text,
  p_jumlah numeric,
  p_tanda int -- +1 untuk menerapkan efek, -1 untuk membatalkan efek
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform set_config('app.lewati_proteksi_saldo', 'true', true);

  if p_tipe = 'pemasukan' then
    update public.dompet
      set saldo = saldo + (p_jumlah * p_tanda)
      where id = p_dompet_id;
  elsif p_tipe = 'pengeluaran' then
    update public.dompet
      set saldo = saldo - (p_jumlah * p_tanda)
      where id = p_dompet_id;
  end if;

  perform set_config('app.lewati_proteksi_saldo', 'false', true);
end;
$$;

create or replace function public.sinkronkan_saldo_dompet()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    perform public.terapkan_efek_saldo(new.dompet_id, new.tipe, new.jumlah, 1);
    return new;

  elsif tg_op = 'DELETE' then
    perform public.terapkan_efek_saldo(old.dompet_id, old.tipe, old.jumlah, -1);
    return old;

  elsif tg_op = 'UPDATE' then
    -- Batalkan efek transaksi lama, lalu terapkan efek baru (aman jika dompet_id berubah)
    perform public.terapkan_efek_saldo(old.dompet_id, old.tipe, old.jumlah, -1);
    perform public.terapkan_efek_saldo(new.dompet_id, new.tipe, new.jumlah, 1);
    return new;
  end if;

  return null;
end;
$$;

create trigger trg_sinkronkan_saldo_dompet
  after insert or update or delete on public.transaksi
  for each row
  execute function public.sinkronkan_saldo_dompet();

-- ===================== 8. TRIGGER: tangani_pengguna_baru =====================
create or replace function public.tangani_pengguna_baru()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_nama_lengkap text;
begin
  v_nama_lengkap := coalesce(
    new.raw_user_meta_data ->> 'nama_lengkap',
    new.raw_user_meta_data ->> 'full_name',
    ''
  );

  -- Buat baris profil pengguna
  insert into public.profil (id, nama_lengkap)
  values (new.id, v_nama_lengkap);

  -- Buat 3 dompet bawaan dengan saldo 0
  insert into public.dompet (pengguna_id, nama, nama_ikon, saldo) values
    (new.id, 'Tunai',         'money',           0),
    (new.id, 'Rekening Bank', 'account_balance', 0),
    (new.id, 'E-Wallet',      'phone_android',   0);

  return new;
end;
$$;

create trigger trg_pengguna_baru_dibuat
  after insert on auth.users
  for each row
  execute function public.tangani_pengguna_baru();

-- ===================== 9. DATA AWAL (SEED) KATEGORI BAWAAN =====================
-- Idempotent (aman dijalankan ulang)

-- Kategori Pemasukan
insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Gaji',         'pemasukan', 'payments',      '#10B981')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Uang Saku',    'pemasukan', 'savings',       '#3B82F6')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Bonus',        'pemasukan', 'card_giftcard', '#8B5CF6')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Hasil Usaha',  'pemasukan', 'store',         '#F59E0B')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Hadiah',       'pemasukan', 'redeem',        '#EC4899')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Lainnya',      'pemasukan', 'more_horiz',    '#6B7280')
on conflict do nothing;

-- Kategori Pengeluaran
insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Makan & Minum', 'pengeluaran', 'restaurant',     '#EF4444')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Transportasi',  'pengeluaran', 'directions_car', '#F97316')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Belanja',       'pengeluaran', 'shopping_bag',   '#A855F7')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Tagihan',       'pengeluaran', 'receipt_long',   '#06B6D4')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Hiburan',       'pengeluaran', 'sports_esports', '#F43F5E')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Kesehatan',     'pengeluaran', 'local_hospital', '#14B8A6')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Pendidikan',    'pengeluaran', 'school',         '#6366F1')
on conflict do nothing;

insert into public.kategori (pengguna_id, nama, tipe, nama_ikon, kode_warna) values
  (null, 'Lainnya',       'pengeluaran', 'more_horiz',     '#9CA3AF')
on conflict do nothing;

-- ===================== 10. RPC: ambil_ringkasan_bulanan =====================
create or replace function public.ambil_ringkasan_bulanan(p_tahun int, p_bulan int)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_pengguna_id uuid := auth.uid();
  v_total_pemasukan numeric;
  v_total_pengeluaran numeric;
  v_per_kategori json;
begin
  select
    coalesce(sum(case when tipe = 'pemasukan' then jumlah else 0 end), 0),
    coalesce(sum(case when tipe = 'pengeluaran' then jumlah else 0 end), 0)
  into v_total_pemasukan, v_total_pengeluaran
  from public.transaksi
  where pengguna_id = v_pengguna_id
    and extract(year from tanggal_transaksi) = p_tahun
    and extract(month from tanggal_transaksi) = p_bulan;

  select json_agg(row_to_json(sub))
  into v_per_kategori
  from (
    select
      k.id as kategori_id,
      k.nama as nama_kategori,
      k.nama_ikon,
      k.kode_warna,
      k.tipe,
      coalesce(sum(t.jumlah), 0) as total
    from public.transaksi t
    join public.kategori k on k.id = t.kategori_id
    where t.pengguna_id = v_pengguna_id
      and extract(year from t.tanggal_transaksi) = p_tahun
      and extract(month from t.tanggal_transaksi) = p_bulan
    group by k.id, k.nama, k.nama_ikon, k.kode_warna, k.tipe
    order by total desc
  ) sub;

  return json_build_object(
    'total_pemasukan', v_total_pemasukan,
    'total_pengeluaran', v_total_pengeluaran,
    'per_kategori', coalesce(v_per_kategori, '[]'::json)
  );
end;
$$;

-- ===================== 11. RPC: ambil_arus_kas_harian =====================
create or replace function public.ambil_arus_kas_harian(p_tahun int, p_bulan int)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_pengguna_id uuid := auth.uid();
  v_hasil json;
begin
  select json_agg(row_to_json(sub) order by sub.hari)
  into v_hasil
  from (
    select
      extract(day from tanggal_transaksi)::int as hari,
      coalesce(sum(case when tipe = 'pemasukan' then jumlah else 0 end), 0) as pemasukan,
      coalesce(sum(case when tipe = 'pengeluaran' then jumlah else 0 end), 0) as pengeluaran
    from public.transaksi
    where pengguna_id = v_pengguna_id
      and extract(year from tanggal_transaksi) = p_tahun
      and extract(month from tanggal_transaksi) = p_bulan
    group by extract(day from tanggal_transaksi)
  ) sub;

  return coalesce(v_hasil, '[]'::json);
end;
$$;

-- ===================== 11B. HAK AKSES (GRANT) ROLE =====================
grant usage on schema public to anon, authenticated;
grant select, update on public.profil to authenticated;
grant select, insert, update, delete on public.dompet to authenticated;
grant select, insert, update, delete on public.kategori to authenticated;
grant select, insert, update, delete on public.transaksi to authenticated;
grant execute on function public.ambil_ringkasan_bulanan(int, int) to authenticated;
grant execute on function public.ambil_arus_kas_harian(int, int) to authenticated;

-- ===================== 12. KUERI VERIFIKASI =====================
-- Jalankan kueri berikut SETELAH migrasi untuk memastikan semuanya benar.

-- 1) Cek tabel ada
select table_name as nama_tabel
from information_schema.tables
where table_schema = 'public'
  and table_name in ('profil', 'dompet', 'kategori', 'transaksi')
order by table_name;

-- 2) Cek RLS aktif
select tablename as nama_tabel, rowsecurity as rls_aktif
from pg_tables
where schemaname = 'public'
  and tablename in ('profil', 'dompet', 'kategori', 'transaksi')
order by tablename;

-- 3) Cek jumlah seed kategori bawaan (harus 14: 6 pemasukan + 8 pengeluaran)
select tipe, count(*) as jumlah
from public.kategori
where pengguna_id is null
group by tipe;

-- ===================== SKENARIO UJI SALDO =====================
-- Jalankan satu per satu setelah ada pengguna terdaftar (atau uji di SQL Editor).
--
-- Langkah 1: Cek 3 dompet bawaan terbuat dengan saldo 0
-- select * from public.dompet where pengguna_id = auth.uid();
--
-- Langkah 2: Tambah transaksi pemasukan 100.000 ke dompet Tunai
-- insert into public.transaksi (pengguna_id, dompet_id, kategori_id, tipe, jumlah, catatan)
-- values (auth.uid(), '<dompet_tunai_id>', '<kategori_gaji_id>', 'pemasukan', 100000, 'Uji pemasukan');
-- => Saldo dompet Tunai harus menjadi 100.000
--
-- Langkah 3: Ubah jumlah menjadi 150.000
-- update public.transaksi set jumlah = 150000 where id = '<transaksi_id>';
-- => Saldo dompet Tunai harus menjadi 150.000
--
-- Langkah 4: Pindah dompet ke Rekening Bank
-- update public.transaksi set dompet_id = '<dompet_rekening_id>' where id = '<transaksi_id>';
-- => Saldo Tunai = 0, Saldo Rekening Bank = 150.000
--
-- Langkah 5: Hapus transaksi
-- delete from public.transaksi where id = '<transaksi_id>';
-- => Saldo Rekening Bank kembali 0
--
-- Selesai! Jika semua saldo sesuai, database siap digunakan.
