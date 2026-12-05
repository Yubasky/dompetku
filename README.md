# DompetKu

**DompetKu: Aplikasi Manajemen Keuangan Pribadi dan Pelacakan Arus Kas Harian Berbasis Flutter dan Supabase**

Aplikasi mobile (Android) untuk mencatat pemasukan/pengeluaran, memantau saldo dompet, mengatur batas anggaran bulanan, dan menganalisis arus kas lewat grafik. Data tersimpan di cloud (Supabase) dan terlindungi Row Level Security.

## Fitur

- **Autentikasi:** daftar, masuk, keluar (email + kata sandi), sesi tersimpan, redirect otomatis.
- **Beranda:** total saldo, pemasukan & pengeluaran bulan ini, progress anggaran (hijau/kuning/merah), daftar dompet, 5 transaksi terbaru, pull-to-refresh.
- **Transaksi (CRUD):** form tambah/ubah, input nominal berformat ribuan, kategori berikon, pilih dompet & tanggal, peringatan jika pengeluaran melebihi saldo, hapus dengan konfirmasi.
- **Riwayat:** dikelompokkan per tanggal + subtotal harian, infinite scroll (20 item), pencarian (debounce 400 ms), filter bulan/tipe/kategori, swipe-to-delete.
- **Statistik:** donut chart pengeluaran per kategori, bar chart pemasukan vs pengeluaran (harian/mingguan), pemilih periode.
- **Profil:** ubah nama, atur anggaran bulanan, kelola dompet & kategori kustom, mode gelap/terang, logout.
- Saldo dompet dijaga otomatis oleh trigger database (tidak bisa diubah manual dari client).

## Tech Stack

Flutter (Material 3), Provider, go_router, fl_chart, intl (`id_ID`), flutter_dotenv, connectivity_plus, shared_preferences, supabase_flutter.
`flutter_localizations` ditambahkan agar date picker & komponen Material tampil berbahasa Indonesia.

## Struktur

```
lib/
  main.dart, app.dart
  core/        constants, theme, utils, router
  models/      profile, wallet, category, transaction_model, monthly_summary
  services/    repository ke Supabase (auth, wallet, category, transaction, profile)
  providers/   state (ChangeNotifier)
  screens/     splash, auth, home, transactions, history, statistics, profile
  widgets/     komponen reusable
supabase/migrations/0001_init.sql
```

Alur data: `screens/widgets → providers → services → Supabase`.

## Setup Supabase

1. Buka [Supabase Dashboard](https://supabase.com/dashboard) → project kamu → **SQL Editor** → **New query**.
2. Salin seluruh isi `supabase/migrations/0001_init.sql`, tempel, lalu **Run**.
3. Jalankan 3 *Query verifikasi* di bagian bawah file:
   - 4 tabel muncul: `profil`, `dompet`, `kategori`, `transaksi`.
   - `rls_aktif = true` untuk keempatnya.
   - Seed kategori: 6 `pemasukan` + 8 `pengeluaran`.
4. **Authentication → Providers → Email:** matikan **Confirm email** untuk demo/pengujian. Jika aktif, pengguna harus verifikasi email sebelum bisa masuk.

### Skema database

| Tabel | Kolom utama |
|---|---|
| `profil` | `id`, `nama_lengkap`, `anggaran_bulanan` |
| `dompet` | `id`, `pengguna_id`, `nama`, `saldo`, `nama_ikon` |
| `kategori` | `id`, `pengguna_id` (NULL = bawaan), `nama`, `tipe`, `nama_ikon`, `kode_warna` |
| `transaksi` | `id`, `pengguna_id`, `dompet_id`, `kategori_id`, `tipe`, `jumlah`, `catatan`, `tanggal_transaksi` |

`tipe` bernilai `pemasukan` atau `pengeluaran`. RPC: `ambil_ringkasan_bulanan(p_tahun, p_bulan)` dan `ambil_arus_kas_harian(p_tahun, p_bulan)`.

## Isi `.env`

Salin `.env.example` menjadi `.env`, lalu isi:

```
SUPABASE_URL=https://<project-ref>.supabase.co
SUPABASE_ANON_KEY=<anon / publishable key>
```

Ambil nilainya di **Project Settings → API**. Gunakan **anon (publishable) key**, jangan pernah `service_role`. File `.env` sudah masuk `.gitignore`.

## Menjalankan

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Checklist Pengujian Manual

- [ ] Daftar akun baru → otomatis masuk (atau diminta verifikasi email jika Confirm email aktif).
- [ ] Setelah daftar: ada 3 dompet (Tunai, Rekening Bank, E-Wallet) bersaldo 0.
- [ ] Tambah pemasukan 100.000 ke Tunai → saldo Tunai 100.000, muncul di Beranda & Riwayat.
- [ ] Ubah nominal menjadi 150.000 → saldo 150.000.
- [ ] Pindahkan transaksi ke Rekening Bank → Tunai 0, Rekening Bank 150.000.
- [ ] Hapus transaksi → saldo kembali 0.
- [ ] Pengeluaran melebihi saldo → muncul peringatan kuning (tetap bisa disimpan).
- [ ] Atur anggaran → progress bar berubah warna: hijau < 80%, kuning 80–99%, merah ≥ 100%.
- [ ] Riwayat: cari, filter bulan/tipe/kategori, reset, swipe-to-delete, scroll memuat batch berikutnya.
- [ ] Statistik: donut & bar chart tampil, toggle Harian/Mingguan, ganti bulan, empty state di bulan kosong.
- [ ] Kategori kustom: tambah, ubah, hapus; kategori yang dipakai transaksi tidak bisa dihapus.
- [ ] Dompet: tambah, ubah, hapus (ada peringatan), dompet terakhir tidak bisa dihapus.
- [ ] Mode gelap tersimpan setelah aplikasi dibuka ulang.
- [ ] **Uji RLS (2 akun):** buat akun A dan B. Data A tidak boleh terlihat di akun B (dompet, transaksi, kategori kustom, profil).
- [ ] **Uji offline:** matikan internet → aksi menampilkan "Tidak ada koneksi internet", aplikasi tidak crash.
- [ ] **Uji layar kecil:** emulator lebar 360 dp → tidak ada teks overflow.

## Troubleshooting

| Masalah | Penyebab & solusi |
|---|---|
| Layar "Konfigurasi belum lengkap" | `.env` belum diisi/terbaca. Pastikan `.env` ada di root, berisi `SUPABASE_URL` & `SUPABASE_ANON_KEY` asli, dan terdaftar di `assets` pubspec. Jalankan ulang app (bukan hot reload). |
| "Tabel database belum dibuat" | SQL migrasi belum dijalankan. Jalankan `0001_init.sql` di SQL Editor. |
| "Anda tidak memiliki akses…" / insert ditolak | RLS menolak. Pastikan sudah login dan `pengguna_id` = `auth.uid()`. Pastikan semua policy dari migrasi terpasang. |
| "Email belum diverifikasi" | Confirm email aktif. Verifikasi lewat email atau matikan opsi tersebut di Supabase. |
| Dompet/profil kosong setelah daftar | Akun dibuat sebelum trigger `tangani_pengguna_baru` terpasang. Daftar akun baru, atau tambah dompet manual di Profil. |
| Saldo tidak berubah | Trigger `sinkronkan_saldo_dompet` belum terpasang. Jalankan ulang migrasi. Saldo tidak bisa diubah manual (sengaja). |
| `LocaleDataException` (`id_ID` belum diinisialisasi) | Pastikan `initializeDateFormatting('id_ID')` dipanggil di `main()` sebelum `runApp` (sudah ada). |
| Kategori tidak bisa dihapus | Kategori sudah dipakai transaksi (relasi `on delete restrict`). Hapus/ubah transaksinya dulu. |
