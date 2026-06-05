import 'package:flutter/foundation.dart';
import '../models/child.dart';
import '../services/children_service.dart';

class ChildrenState extends ChangeNotifier {
  List<Child> _items = const [];
  bool _loading = false;
  String? _error;
  bool _loaded = false;

  List<Child> get items => _items;
  bool get isLoading => _loading;
  bool get isLoaded => _loaded;
  String? get error => _error;

  Future<void> load({bool force = false}) async {
    if (_loading) return;
    if (_loaded && !force) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await ChildrenService.instance.list();
      _loaded = true;
    } catch (e) {
      _error = 'No pudimos cargar a tus hijos. Intenta de nuevo.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Child? byId(String id) {
    try {
      return _items.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
