import '../core/utils/error_mapper.dart';
import '../models/wallet.dart';
import '../services/wallet_service.dart';
import 'load_state.dart';

class WalletProvider extends BaseProvider {
  WalletProvider({WalletService? service})
      : _service = service ?? WalletService();

  final WalletService _service;

  List<Wallet> _wallets = const [];
  LoadState _state = LoadState.idle;
  String? _error;

  List<Wallet> get wallets => _wallets;
  LoadState get state => _state;
  String? get error => _error;
  double get totalBalance => _wallets.fold(0.0, (sum, w) => sum + w.balance);

  Wallet? findById(String id) {
    for (final w in _wallets) {
      if (w.id == id) return w;
    }
    return null;
  }

  Future<void> load() async {
    _state = LoadState.loading;
    _error = null;
    notifyListeners();
    try {
      _wallets = await _service.fetchAll();
      _state = LoadState.success;
    } catch (e) {
      _error = mapException(e).message;
      _state = LoadState.error;
    }
    notifyListeners();
  }

  Future<bool> add({required String name, required String iconName}) async {
    final ok = await runAction(
      () => _service.add(name: name.trim(), iconName: iconName),
    );
    if (ok) await load();
    return ok;
  }

  Future<bool> update({
    required String id,
    required String name,
    required String iconName,
  }) async {
    final ok = await runAction(
      () => _service.update(id: id, name: name.trim(), iconName: iconName),
    );
    if (ok) await load();
    return ok;
  }

  /// Hapus dompet. Dompet terakhir tidak boleh dihapus.
  Future<bool> delete(String id) async {
    if (_wallets.length <= 1) {
      return runAction(
        () => Future<void>.error(
          const AppException('Dompet terakhir tidak dapat dihapus.'),
        ),
      );
    }
    final ok = await runAction(() => _service.delete(id));
    if (ok) await load();
    return ok;
  }

  void reset() {
    _wallets = const [];
    _state = LoadState.idle;
    _error = null;
    notifyListeners();
  }
}
