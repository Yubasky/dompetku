import '../core/utils/error_mapper.dart';
import '../models/category.dart';
import '../services/category_service.dart';
import 'load_state.dart';

class CategoryProvider extends BaseProvider {
  CategoryProvider({CategoryService? service})
      : _service = service ?? CategoryService();

  final CategoryService _service;

  List<Category> _categories = const [];
  LoadState _state = LoadState.idle;
  String? _error;

  List<Category> get categories => _categories;
  LoadState get state => _state;
  String? get error => _error;

  List<Category> byType(String type) =>
      _categories.where((c) => c.type == type).toList();

  Category? findById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> load() async {
    _state = LoadState.loading;
    _error = null;
    notifyListeners();
    try {
      _categories = await _service.fetchAll();
      _state = LoadState.success;
    } catch (e) {
      _error = mapException(e).message;
      _state = LoadState.error;
    }
    notifyListeners();
  }

  Future<bool> add({
    required String name,
    required String type,
    required String iconName,
    required String colorHex,
  }) async {
    final ok = await runAction(
      () => _service.add(
        name: name.trim(),
        type: type,
        iconName: iconName,
        colorHex: colorHex,
      ),
    );
    if (ok) await load();
    return ok;
  }

  Future<bool> update({
    required String id,
    required String name,
    required String iconName,
    required String colorHex,
  }) async {
    final ok = await runAction(
      () => _service.update(
        id: id,
        name: name.trim(),
        iconName: iconName,
        colorHex: colorHex,
      ),
    );
    if (ok) await load();
    return ok;
  }

  Future<bool> delete(String id) async {
    final ok = await runAction(() => _service.delete(id));
    if (ok) await load();
    return ok;
  }

  void reset() {
    _categories = const [];
    _state = LoadState.idle;
    _error = null;
    notifyListeners();
  }
}
