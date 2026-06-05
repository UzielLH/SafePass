import 'package:flutter/foundation.dart';
import '../models/trusted_contact.dart';
import '../services/contacts_service.dart';

class ContactsState extends ChangeNotifier {
  List<TrustedContact> _items = const [];
  bool _loading = false;
  String? _error;
  bool _loaded = false;
  String _query = '';

  List<TrustedContact> get items => _items;
  List<TrustedContact> get emergencyItems =>
      _items.where((c) => c.isEmergencyContact).toList();
  bool get isLoading => _loading;
  bool get isLoaded => _loaded;
  String? get error => _error;
  String get query => _query;

  Future<void> load({bool force = false}) async {
    if (_loading) return;
    if (_loaded && !force) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await ContactsService.instance.list(query: _query.isEmpty ? null : _query);
      _loaded = true;
    } catch (e) {
      _error = 'No pudimos cargar los contactos.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> setQuery(String q) async {
    _query = q;
    notifyListeners();
    _loaded = false;
    await load(force: true);
  }

  Future<bool> create(TrustedContact c) async {
    try {
      final created = await ContactsService.instance.create(c);
      _items = [..._items, created];
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'No pudimos guardar el contacto.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> update(TrustedContact c) async {
    try {
      final updated = await ContactsService.instance.update(c);
      _items = _items.map((x) => x.id == updated.id ? updated : x).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'No pudimos actualizar el contacto.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await ContactsService.instance.delete(id);
      _items = _items.where((c) => c.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'No pudimos eliminar el contacto.';
      notifyListeners();
      return false;
    }
  }
}
