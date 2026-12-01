-- =============================================================
-- DompetKu — Migration 0001_init.sql
-- Jalankan file ini SEKALI di Supabase SQL Editor
-- =============================================================

-- ===================== EXTENSIONS =====================
create extension if not exists "pgcrypto";

-- ===================== 1. TABEL profiles =====================
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  monthly_budget numeric(14,2) not null default 0
    check (monthly_budget >= 0),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- RLS profiles
create policy "profiles_select_own"
  on public.profiles for select
  using (id = (select auth.uid()));

create policy "profiles_update_own"
  on public.profiles for update
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- ===================== 2. TABEL wallets =====================
create table if not exists public.wallets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  balance numeric(14,2) not null default 0,
  icon_name text not null default 'wallet',
  created_at timestamptz not null default now(),
  unique (user_id, name)
);

alter table public.wallets enable row level security;

-- RLS wallets
create policy "wallets_select_own"
  on public.wallets for select
  using (user_id = (select auth.uid()));

create policy "wallets_insert_own"
  on public.wallets for insert
  with check (user_id = (select auth.uid()));

create policy "wallets_update_own"
  on public.wallets for update
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "wallets_delete_own"
  on public.wallets for delete
  using (user_id = (select auth.uid()));

-- Proteksi kolom balance: tolak update langsung dari client
create or replace function public.protect_wallet_balance()
returns trigger
language plpgsql
as $$
begin
  if current_setting('app.bypass_balance_protection', true) = 'true' then
    return new;
  end if;
  if new.balance is distinct from old.balance then
    raise exception 'Saldo dompet tidak boleh diubah secara manual. Saldo diperbarui otomatis melalui transaksi.';
  end if;
  return new;
end;
$$;

create trigger trg_protect_wallet_balance
  before update on public.wallets
  for each row
  execute function public.protect_wallet_balance();

-- ===================== 3. TABEL categories =====================
create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  name text not null,
  type text not null check (type in ('income', 'expense')),
  icon_name text not null,
  color_hex text not null check (color_hex ~ '^#[0-9A-Fa-f]{6}$'),
  created_at timestamptz not null default now()
);

-- Unique index untuk kategori sistem (user_id IS NULL)
create unique index if not exists idx_categories_system
  on public.categories (lower(name), type)
  where user_id is null;

-- Unique index untuk kategori user
create unique index if not exists idx_categories_user
  on public.categories (user_id, lower(name), type)
  where user_id is not null;

alter table public.categories enable row level security;

-- RLS categories
create policy "categories_select"
  on public.categories for select
  using (user_id is null or user_id = (select auth.uid()));

create policy "categories_insert_own"
  on public.categories for insert
  with check (user_id = (select auth.uid()));

create policy "categories_update_own"
  on public.categories for update
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "categories_delete_own"
  on public.categories for delete
  using (user_id = (select auth.uid()));

-- ===================== 4. TABEL transactions =====================
create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  wallet_id uuid not null references public.wallets(id) on delete cascade,
  category_id uuid not null references public.categories(id) on delete restrict,
  type text not null check (type in ('income', 'expense')),
  amount numeric(14,2) not null check (amount > 0),
  note text,
  transaction_date date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Indexes
create index if not exists idx_transactions_user_date
  on public.transactions (user_id, transaction_date desc);

create index if not exists idx_transactions_user_category
  on public.transactions (user_id, category_id);

create index if not exists idx_transactions_wallet
  on public.transactions (wallet_id);

alter table public.transactions enable row level security;

-- RLS transactions
create policy "transactions_select_own"
  on public.transactions for select
  using (user_id = (select auth.uid()));

create policy "transactions_insert_own"
  on public.transactions for insert
  with check (user_id = (select auth.uid()));

create policy "transactions_update_own"
  on public.transactions for update
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "transactions_delete_own"
  on public.transactions for delete
  using (user_id = (select auth.uid()));

-- ===================== 5. TRIGGER: set_updated_at =====================
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_set_updated_at
  before update on public.transactions
  for each row
  execute function public.set_updated_at();

-- ===================== 6. TRIGGER: validate_transaction =====================
create or replace function public.validate_transaction()
returns trigger
language plpgsql
as $$
declare
  v_wallet_user_id uuid;
  v_cat_user_id uuid;
  v_cat_type text;
begin
  -- Cek wallet milik user
  select user_id into v_wallet_user_id
    from public.wallets where id = new.wallet_id;

  if v_wallet_user_id is null then
    raise exception 'Dompet tidak ditemukan.';
  end if;

  if v_wallet_user_id <> new.user_id then
    raise exception 'Dompet bukan milik pengguna ini.';
  end if;

  -- Cek kategori milik user atau sistem
  select user_id, type into v_cat_user_id, v_cat_type
    from public.categories where id = new.category_id;

  if v_cat_type is null then
    raise exception 'Kategori tidak ditemukan.';
  end if;

  if v_cat_user_id is not null and v_cat_user_id <> new.user_id then
    raise exception 'Kategori bukan milik pengguna ini.';
  end if;

  -- Cek tipe konsisten
  if new.type <> v_cat_type then
    raise exception 'Tipe transaksi (%) tidak sesuai dengan tipe kategori (%).', new.type, v_cat_type;
  end if;

  return new;
end;
$$;

create trigger trg_validate_transaction
  before insert or update on public.transactions
  for each row
  execute function public.validate_transaction();

-- ===================== 7. TRIGGER: sync_wallet_balance =====================
create or replace function public.apply_balance_effect(
  p_wallet_id uuid,
  p_type text,
  p_amount numeric,
  p_sign int
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform set_config('app.bypass_balance_protection', 'true', true);

  if p_type = 'income' then
    update public.wallets
      set balance = balance + (p_amount * p_sign)
      where id = p_wallet_id;
  elsif p_type = 'expense' then
    update public.wallets
      set balance = balance - (p_amount * p_sign)
      where id = p_wallet_id;
  end if;

  perform set_config('app.bypass_balance_protection', 'false', true);
end;
$$;

create or replace function public.sync_wallet_balance()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    perform public.apply_balance_effect(new.wallet_id, new.type, new.amount, 1);
    return new;

  elsif tg_op = 'DELETE' then
    perform public.apply_balance_effect(old.wallet_id, old.type, old.amount, -1);
    return old;

  elsif tg_op = 'UPDATE' then
    -- Batalkan efek OLD, terapkan efek NEW (aman jika wallet_id berubah)
    perform public.apply_balance_effect(old.wallet_id, old.type, old.amount, -1);
    perform public.apply_balance_effect(new.wallet_id, new.type, new.amount, 1);
    return new;
  end if;

  return null;
end;
$$;

create trigger trg_sync_wallet_balance
  after insert or update or delete on public.transactions
  for each row
  execute function public.sync_wallet_balance();

-- ===================== 8. TRIGGER: handle_new_user =====================
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_full_name text;
begin
  v_full_name := new.raw_user_meta_data ->> 'full_name';

  -- Buat profil
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(v_full_name, ''));

  -- Buat 3 dompet default
  insert into public.wallets (user_id, name, icon_name, balance) values
    (new.id, 'Tunai',         'money',          0),
    (new.id, 'Rekening Bank', 'account_balance', 0),
    (new.id, 'E-Wallet',      'phone_android',   0);

  return new;
end;
$$;

-- Trigger pada auth.users
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();

-- ===================== 9. SEED KATEGORI BAWAAN =====================
-- Income categories
insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Gaji',         'income', 'payments',      '#10B981')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Uang Saku',    'income', 'savings',       '#3B82F6')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Bonus',        'income', 'card_giftcard', '#8B5CF6')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Hasil Usaha',  'income', 'store',         '#F59E0B')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Hadiah',       'income', 'redeem',        '#EC4899')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Lainnya',      'income', 'more_horiz',    '#6B7280')
on conflict do nothing;

-- Expense categories
insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Makan & Minum',  'expense', 'restaurant',     '#EF4444')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Transportasi',   'expense', 'directions_car', '#F97316')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Belanja',         'expense', 'shopping_bag',   '#A855F7')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Tagihan',         'expense', 'receipt_long',   '#06B6D4')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Hiburan',         'expense', 'sports_esports', '#F43F5E')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Kesehatan',       'expense', 'local_hospital', '#14B8A6')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Pendidikan',      'expense', 'school',         '#6366F1')
on conflict do nothing;

insert into public.categories (user_id, name, type, icon_name, color_hex) values
  (null, 'Lainnya',         'expense', 'more_horiz',     '#9CA3AF')
on conflict do nothing;

-- ===================== 10. RPC: get_monthly_summary =====================
create or replace function public.get_monthly_summary(p_year int, p_month int)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_total_income numeric;
  v_total_expense numeric;
  v_per_category json;
begin
  select
    coalesce(sum(case when type = 'income' then amount else 0 end), 0),
    coalesce(sum(case when type = 'expense' then amount else 0 end), 0)
  into v_total_income, v_total_expense
  from public.transactions
  where user_id = v_user_id
    and extract(year from transaction_date) = p_year
    and extract(month from transaction_date) = p_month;

  select json_agg(row_to_json(sub))
  into v_per_category
  from (
    select
      c.id as category_id,
      c.name as category_name,
      c.icon_name,
      c.color_hex,
      c.type,
      coalesce(sum(t.amount), 0) as total
    from public.transactions t
    join public.categories c on c.id = t.category_id
    where t.user_id = v_user_id
      and extract(year from t.transaction_date) = p_year
      and extract(month from t.transaction_date) = p_month
    group by c.id, c.name, c.icon_name, c.color_hex, c.type
    order by total desc
  ) sub;

  return json_build_object(
    'total_income', v_total_income,
    'total_expense', v_total_expense,
    'per_category', coalesce(v_per_category, '[]'::json)
  );
end;
$$;

-- ===================== 11. RPC: get_daily_cashflow =====================
create or replace function public.get_daily_cashflow(p_year int, p_month int)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_result json;
begin
  select json_agg(row_to_json(sub) order by sub.day)
  into v_result
  from (
    select
      extract(day from transaction_date)::int as day,
      coalesce(sum(case when type = 'income' then amount else 0 end), 0) as income,
      coalesce(sum(case when type = 'expense' then amount else 0 end), 0) as expense
    from public.transactions
    where user_id = v_user_id
      and extract(year from transaction_date) = p_year
      and extract(month from transaction_date) = p_month
    group by extract(day from transaction_date)
  ) sub;

  return coalesce(v_result, '[]'::json);
end;
$$;

-- ===================== 12. QUERY VERIFIKASI =====================
-- Jalankan query berikut SETELAH migration untuk memastikan semuanya benar.

-- Cek tabel ada
select table_name from information_schema.tables
where table_schema = 'public'
  and table_name in ('profiles', 'wallets', 'categories', 'transactions')
order by table_name;

-- Cek RLS aktif
select tablename, rowsecurity from pg_tables
where schemaname = 'public'
  and tablename in ('profiles', 'wallets', 'categories', 'transactions');

-- Cek jumlah seed kategori (harus 14: 6 income + 8 expense)
select type, count(*) from public.categories
where user_id is null
group by type;

-- ===================== SKENARIO UJI SALDO =====================
-- Jalankan satu per satu setelah mendaftar user baru melalui aplikasi.
--
-- Langkah 1: Cek dompet default terbuat (harus 3 dompet, saldo 0)
-- select * from public.wallets where user_id = auth.uid();
--
-- Langkah 2: Insert transaksi pemasukan 100.000 ke dompet Tunai
-- insert into public.transactions (user_id, wallet_id, category_id, type, amount, note)
-- values (auth.uid(), '<wallet_tunai_id>', '<kategori_gaji_id>', 'income', 100000, 'Uji pemasukan');
-- => Saldo dompet Tunai harus menjadi 100.000
--
-- Langkah 3: Update amount menjadi 150.000
-- update public.transactions set amount = 150000 where id = '<transaction_id>';
-- => Saldo dompet Tunai harus menjadi 150.000
--
-- Langkah 4: Pindah wallet ke Rekening Bank
-- update public.transactions set wallet_id = '<wallet_rekening_id>' where id = '<transaction_id>';
-- => Saldo Tunai = 0, Saldo Rekening Bank = 150.000
--
-- Langkah 5: Delete transaksi
-- delete from public.transactions where id = '<transaction_id>';
-- => Saldo Rekening Bank kembali 0
--
-- Selesai! Jika semua saldo sesuai, database siap digunakan.
