import '../core/utils/error_mapper.dart';
import '../models/profile.dart';
import '../services/profile_service.dart';
import 'load_state.dart';

class ProfileProvider extends BaseProvider {
  ProfileProvider({ProfileService? service})
      : _service = service ?? ProfileService();

  final ProfileService _service;

  Profile? _profile;
  LoadState _state = LoadState.idle;
  String? _error;

  static const Profile _blank = Profile(id: '', fullName: '', monthlyBudget: 0);

  Profile? get profile => _profile;
  LoadState get state => _state;
  String? get error => _error;
  double get monthlyBudget => _profile?.monthlyBudget ?? 0;
  String get fullName => _profile?.fullName ?? '';
  String get firstName => _profile?.firstName ?? 'Pengguna';

  Future<void> load({String fallbackName = ''}) async {
    _state = LoadState.loading;
    _error = null;
    notifyListeners();
    try {
      final result = await _service.fetch();
      _profile =
          result ?? Profile(id: '', fullName: fallbackName, monthlyBudget: 0);
      _state = LoadState.success;
    } catch (e) {
      _error = mapException(e).message;
      _state = LoadState.error;
    }
    notifyListeners();
  }

  Future<bool> updateName(String name) async {
    final ok = await runAction(() => _service.updateName(name.trim()));
    if (ok) {
      _profile = (_profile ?? _blank).copyWith(fullName: name.trim());
      notifyListeners();
    }
    return ok;
  }

  Future<bool> updateBudget(double budget) async {
    final ok = await runAction(() => _service.updateBudget(budget));
    if (ok) {
      _profile = (_profile ?? _blank).copyWith(monthlyBudget: budget);
      notifyListeners();
    }
    return ok;
  }

  void reset() {
    _profile = null;
    _state = LoadState.idle;
    _error = null;
    notifyListeners();
  }
}
