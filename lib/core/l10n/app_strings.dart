import 'package:flutter/material.dart';

/// Kamus teks dwibahasa (Indonesia & Inggris) untuk DompetKu
class S {
  final bool en;
  const S(this.en);

  static S of(BuildContext context) {
    final code = Localizations.maybeLocaleOf(context)?.languageCode ?? 'id';
    return S(code == 'en');
  }

  String t(String id, String eng) => en ? eng : id;

  // Umum
  String get cancel => t('Batal', 'Cancel');
  String get save => t('Simpan', 'Save');
  String get delete => t('Hapus', 'Delete');
  String get retry => t('Coba lagi', 'Try again');
  String get loadFailed => t('Gagal memuat data', 'Failed to load data');
  String get all => t('Semua', 'All');
  String get reset => t('Reset', 'Reset');

  // Navigasi
  String get navHome => t('Beranda', 'Home');
  String get navHistory => t('Riwayat', 'History');
  String get navStats => t('Statistik', 'Statistics');
  String get navProfile => t('Profil', 'Profile');
  String get addTransaction => t('Tambah transaksi', 'Add transaction');

  // Auth
  String get tagline =>
      t('Catat uang, kendalikan arus kas', 'Track money, master your cashflow');
  String get welcomeBack => t('Selamat Datang Kembali', 'Welcome Back');
  String get loginSubtitle => t(
        'Masuk untuk memantau saldo & arus kas harianmu',
        'Sign in to monitor your balance & daily cashflow',
      );
  String get loginTitle => t('Masuk ke Akun', 'Sign In');
  String get email => t('Email', 'Email');
  String get password => t('Kata sandi', 'Password');
  String get confirmPassword => t('Konfirmasi kata sandi', 'Confirm password');
  String get fullName => t('Nama lengkap', 'Full name');
  String get signIn => t('Masuk', 'Sign In');
  String get signUp => t('Daftar', 'Sign Up');
  String get noAccount => t('Belum punya akun?', "Don't have an account?");
  String get registerNow => t('Daftar sekarang', 'Sign up now');
  String get haveAccount => t('Sudah punya akun?', 'Already have an account?');
  String get createAccount => t('Buat Akun Baru', 'Create Account');
  String get registerSubtitle => t(
        'Mulai catat keuanganmu dengan rapi & aman',
        'Start tracking your finances neatly & securely',
      );
  String get forgotPassword => t('Lupa kata sandi?', 'Forgot password?');
  String get forgotPasswordTitle =>
      t('Atur Ulang Kata Sandi', 'Reset Password');
  String get forgotPasswordDesc => t(
        'Masukkan email yang terdaftar. Kami akan mengirim tautan konfirmasi ke Gmail/email Anda.',
        'Enter your registered email. We will send a confirmation link to your email.',
      );
  String get sendLink => t('Kirim Tautan', 'Send Link');
  String get resetSent => t(
        'Tautan atur ulang kata sandi telah dikirim ke email Anda. Cek kotak masuk atau folder spam.',
        'A password reset link has been sent to your email. Check your inbox or spam folder.',
      );
  String get newPassword => t('Kata sandi baru', 'New password');
  String get savePassword => t('Simpan Kata Sandi', 'Save Password');
  String get passwordUpdated => t(
        'Kata sandi berhasil diperbarui!',
        'Password updated successfully!',
      );

  // Beranda
  String greeting(int hour) {
    if (hour < 11) return t('Selamat pagi', 'Good morning');
    if (hour < 15) return t('Selamat siang', 'Good afternoon');
    if (hour < 19) return t('Selamat sore', 'Good evening');
    return t('Selamat malam', 'Good night');
  }

  String get totalBalance => t('Total Saldo', 'Total Balance');
  String get income => t('Pemasukan', 'Income');
  String get expense => t('Pengeluaran', 'Expense');
  String get incomeShort => t('Masuk', 'In');
  String get expenseShort => t('Keluar', 'Out');
  String get myWallets => t('Dompet Saya', 'My Wallets');
  String get manage => t('Kelola', 'Manage');
  String get recentTransactions =>
      t('Transaksi Terbaru', 'Recent Transactions');
  String get seeAll => t('Lihat semua', 'See all');
  String get noTransactions => t('Belum ada transaksi', 'No transactions yet');
  String get emptyTxHomeMsg => t(
        'Ketuk tombol + di bawah untuk mencatat pemasukan atau pengeluaran pertamamu.',
        'Tap the + button below to record your first income or expense.',
      );
  String get recordNow => t('Catat sekarang', 'Record now');

  // Anggaran
  String get setBudgetTitle => t('Atur batas anggaran', 'Set monthly budget');
  String get setBudgetSub => t(
        'Pantau pengeluaran bulanan agar tetap terkendali',
        'Keep your monthly spending under control',
      );
  String get monthlyBudget => t('Anggaran Bulan Ini', 'Monthly Budget');
  String get budgetSafe => t('Aman', 'Safe');
  String get budgetWarn => t('Hampir penuh', 'Near limit');
  String get budgetOver => t('Melebihi batas', 'Over limit');

  // Riwayat & Statistik
  String get historyTitle => t('Riwayat Transaksi', 'Transaction History');
  String get searchHint =>
      t('Cari catatan atau kategori...', 'Search notes or categories...');
  String get category => t('Kategori', 'Category');
  String get statsTitle => t('Statistik', 'Statistics');
  String get cashflowNet => t('Selisih Arus Kas', 'Net Cashflow');
  String get expenseByCategory =>
      t('Pengeluaran per Kategori', 'Expenses by Category');
  String get cashflow => t('Arus Kas', 'Cashflow');
  String get daily => t('Harian', 'Daily');
  String get weekly => t('Mingguan', 'Weekly');

  // Profil & Pengaturan
  String get profileTitle => t('Profil', 'Profile');
  String get accountBudget => t('Akun & Anggaran', 'Account & Budget');
  String get settingsData => t('Pengaturan & Data', 'Settings & Data');
  String get manageWallets => t('Kelola dompet', 'Manage wallets');
  String get manageWalletsSub =>
      t('Tambah, ubah nama, atau atur ikon', 'Add, rename, or set icons');
  String get manageCategories => t('Kelola kategori', 'Manage categories');
  String get manageCategoriesSub => t(
        'Buat kategori kustom sesuai kebutuhan',
        'Create custom categories as needed',
      );
  String get appearanceLanguage =>
      t('Pengaturan Tampilan & Bahasa', 'Appearance & Language');
  String get darkMode => t('Mode gelap', 'Dark mode');
  String get logout => t('Keluar dari akun', 'Sign out');
  String get settingsTitle => t('Pengaturan', 'Settings');
  String get languageLabel => t('Bahasa', 'Language');
  String get themeColorLabel => t('Tema Warna', 'Color Theme');
  String get fontFamilyLabel => t('Jenis Huruf', 'Font Family');
  String get fontSizeLabel => t('Ukuran Teks', 'Text Size');
  String get previewLabel => t('Pratinjau Tampilan', 'Live Preview');
  String get resetDefault =>
      t('Kembalikan ke pengaturan awal', 'Reset to default');
}

