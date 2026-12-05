/// Konstanta umum aplikasi DompetKu
class AppConstants {
  AppConstants._();

  static const String appName = 'DompetKu';
  static const String appTagline = 'Catat uang, kendalikan arus kas';
  static const int paginationLimit = 20;
  static const int searchDebounceMs = 400;
  static const int maxNoteLength = 100;
  static const String defaultLocale = 'id_ID';
  static const String currencySymbol = 'Rp';

  /// Nilai kolom `tipe` di database
  static const String typeIncome = 'pemasukan';
  static const String typeExpense = 'pengeluaran';

  static const String prefDarkMode = 'dark_mode';
}
