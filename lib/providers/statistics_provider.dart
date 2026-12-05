import '../core/utils/error_mapper.dart';
import '../models/monthly_summary.dart';
import '../services/transaction_service.dart';
import 'load_state.dart';

/// Satu titik data bar chart (hari atau minggu)
class BarPoint {
  final String label;
  final double income;
  final double expense;

  const BarPoint({
    required this.label,
    required this.income,
    required this.expense,
  });
}

class StatisticsProvider extends BaseProvider {
  StatisticsProvider({TransactionService? service})
      : _service = service ?? TransactionService() {
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
  }

  final TransactionService _service;

  late int _year;
  late int _month;
  bool _weekly = false;
  MonthlySummary _summary = const MonthlySummary.empty();
  List<DailyFlow> _daily = const [];
  LoadState _state = LoadState.idle;
  String? _error;
  int _requestId = 0;

  int get year => _year;
  int get month => _month;
  bool get weekly => _weekly;
  MonthlySummary get summary => _summary;
  LoadState get state => _state;
  String? get error => _error;

  bool get hasData =>
      _summary.totalIncome > 0 ||
      _summary.totalExpense > 0 ||
      _daily.isNotEmpty;

  /// Data bar chart: harian (1..N) atau mingguan (M1..M5)
  List<BarPoint> get bars {
    final daysInMonth = DateTime(_year, _month + 1, 0).day;
    final byDay = {for (final d in _daily) d.day: d};
    if (!_weekly) {
      return List.generate(daysInMonth, (i) {
        final d = byDay[i + 1];
        return BarPoint(
          label: '${i + 1}',
          income: d?.income ?? 0,
          expense: d?.expense ?? 0,
        );
      });
    }
    final weekCount = ((daysInMonth - 1) ~/ 7) + 1;
    final income = List<double>.filled(weekCount, 0);
    final expense = List<double>.filled(weekCount, 0);
    for (final d in _daily) {
      final idx = ((d.day - 1) ~/ 7).clamp(0, weekCount - 1);
      income[idx] += d.income;
      expense[idx] += d.expense;
    }
    return List.generate(
      weekCount,
      (i) =>
          BarPoint(label: 'M${i + 1}', income: income[i], expense: expense[i]),
    );
  }

  Future<void> load() async {
    final id = ++_requestId;
    _state = LoadState.loading;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait<Object>([
        _service.monthlySummary(_year, _month),
        _service.dailyCashflow(_year, _month),
      ]);
      if (id != _requestId) return;
      _summary = results[0] as MonthlySummary;
      _daily = results[1] as List<DailyFlow>;
      _state = LoadState.success;
    } catch (e) {
      if (id != _requestId) return;
      _error = mapException(e).message;
      _state = LoadState.error;
    }
    notifyListeners();
  }

  Future<void> setPeriod(int year, int month) {
    _year = year;
    _month = month;
    return load();
  }

  Future<void> previousMonth() {
    final d = DateTime(_year, _month - 1);
    return setPeriod(d.year, d.month);
  }

  Future<void> nextMonth() {
    final d = DateTime(_year, _month + 1);
    return setPeriod(d.year, d.month);
  }

  void setWeekly(bool value) {
    _weekly = value;
    notifyListeners();
  }

  void reset() {
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
    _weekly = false;
    _summary = const MonthlySummary.empty();
    _daily = const [];
    _state = LoadState.idle;
    _error = null;
    notifyListeners();
  }
}
