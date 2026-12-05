import '../core/constants/app_constants.dart';
import '../core/utils/error_mapper.dart';
import '../models/monthly_summary.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import 'load_state.dart';

/// Provider transaksi: data Home (terbaru + ringkasan bulan ini),
/// riwayat (filter + pagination), serta simpan/hapus.
class TransactionProvider extends BaseProvider {
  TransactionProvider({TransactionService? service})
      : _service = service ?? TransactionService() {
    final now = DateTime.now();
    _filterYear = now.year;
    _filterMonth = now.month;
  }

  final TransactionService _service;

  // ---------- Home ----------
  List<TransactionModel> _recent = const [];
  MonthlySummary _monthSummary = const MonthlySummary.empty();
  LoadState _homeState = LoadState.idle;
  String? _homeError;

  List<TransactionModel> get recent => _recent;
  MonthlySummary get monthSummary => _monthSummary;
  LoadState get homeState => _homeState;
  String? get homeError => _homeError;

  Future<void> loadHome() async {
    _homeState = LoadState.loading;
    _homeError = null;
    notifyListeners();
    try {
      final now = DateTime.now();
      final results = await Future.wait<Object>([
        _service.fetchRecent(),
        _service.monthlySummary(now.year, now.month),
      ]);
      _recent = results[0] as List<TransactionModel>;
      _monthSummary = results[1] as MonthlySummary;
      _homeState = LoadState.success;
    } catch (e) {
      _homeError = mapException(e).message;
      _homeState = LoadState.error;
    }
    notifyListeners();
  }

  // ---------- Riwayat ----------
  List<TransactionModel> _items = const [];
  LoadState _historyState = LoadState.idle;
  String? _historyError;
  bool _hasMore = true;
  bool _loadingMore = false;
  int _requestId = 0;

  late int _filterYear;
  late int _filterMonth;
  String? _filterType;
  String? _filterCategoryId;
  String? _filterCategoryName;
  String _search = '';

  List<TransactionModel> get items => _items;
  LoadState get historyState => _historyState;
  String? get historyError => _historyError;
  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;
  int get filterYear => _filterYear;
  int get filterMonth => _filterMonth;
  String? get filterType => _filterType;
  String? get filterCategoryId => _filterCategoryId;
  String? get filterCategoryName => _filterCategoryName;
  String get search => _search;

  bool get hasActiveFilter {
    final now = DateTime.now();
    return _filterType != null ||
        _filterCategoryId != null ||
        _search.isNotEmpty ||
        _filterYear != now.year ||
        _filterMonth != now.month;
  }

  Future<void> loadHistory() async {
    final id = ++_requestId;
    _historyState = LoadState.loading;
    _historyError = null;
    _hasMore = true;
    notifyListeners();
    try {
      final result = await _service.fetch(
        offset: 0,
        year: _filterYear,
        month: _filterMonth,
        type: _filterType,
        categoryId: _filterCategoryId,
        search: _search,
      );
      if (id != _requestId) return;
      _items = result;
      _hasMore = result.length >= AppConstants.paginationLimit;
      _historyState = LoadState.success;
    } catch (e) {
      if (id != _requestId) return;
      _historyError = mapException(e).message;
      _historyState = LoadState.error;
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore || _historyState != LoadState.success) return;
    final id = _requestId;
    _loadingMore = true;
    notifyListeners();
    try {
      final result = await _service.fetch(
        offset: _items.length,
        year: _filterYear,
        month: _filterMonth,
        type: _filterType,
        categoryId: _filterCategoryId,
        search: _search,
      );
      if (id == _requestId) {
        _items = [..._items, ...result];
        _hasMore = result.length >= AppConstants.paginationLimit;
      }
    } catch (e) {
      _historyError = mapException(e).message;
      _hasMore = false;
    }
    _loadingMore = false;
    notifyListeners();
  }

  Future<void> setMonth(int year, int month) {
    _filterYear = year;
    _filterMonth = month;
    return loadHistory();
  }

  Future<void> setType(String? type) {
    _filterType = type;
    return loadHistory();
  }

  Future<void> setCategory(String? id, String? name) {
    _filterCategoryId = id;
    _filterCategoryName = name;
    return loadHistory();
  }

  Future<void> setSearch(String query) {
    _search = query.trim();
    return loadHistory();
  }

  Future<void> resetFilter() {
    final now = DateTime.now();
    _filterYear = now.year;
    _filterMonth = now.month;
    _filterType = null;
    _filterCategoryId = null;
    _filterCategoryName = null;
    _search = '';
    return loadHistory();
  }

  // ---------- Simpan / Hapus ----------
  bool _saving = false;
  bool get saving => _saving;

  /// Tambah (id == null) atau ubah transaksi
  Future<bool> save({
    String? id,
    required String walletId,
    required String categoryId,
    required String type,
    required double amount,
    required String note,
    required DateTime date,
  }) async {
    if (_saving) return false;
    _saving = true;
    notifyListeners();
    final ok = await runAction(() {
      if (id == null) {
        return _service.add(
          walletId: walletId,
          categoryId: categoryId,
          type: type,
          amount: amount,
          note: note,
          date: date,
        );
      }
      return _service.update(
        id: id,
        walletId: walletId,
        categoryId: categoryId,
        type: type,
        amount: amount,
        note: note,
        date: date,
      );
    });
    _saving = false;
    notifyListeners();
    return ok;
  }

  /// Hapus transaksi. Item langsung dibuang dari daftar (optimistis)
  /// agar kompatibel dengan swipe-to-delete.
  Future<bool> delete(String id) async {
    _items = _items.where((t) => t.id != id).toList();
    _recent = _recent.where((t) => t.id != id).toList();
    notifyListeners();
    return runAction(() => _service.delete(id));
  }

  void reset() {
    final now = DateTime.now();
    _recent = const [];
    _monthSummary = const MonthlySummary.empty();
    _homeState = LoadState.idle;
    _items = const [];
    _historyState = LoadState.idle;
    _hasMore = true;
    _filterYear = now.year;
    _filterMonth = now.month;
    _filterType = null;
    _filterCategoryId = null;
    _filterCategoryName = null;
    _search = '';
    notifyListeners();
  }
}
