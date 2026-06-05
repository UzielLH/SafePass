import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/user_role.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';

class AuthState extends ChangeNotifier {
  AppUser? _user;
  UserRole? _selectedRole; // chosen on splash before login
  bool _loading = false;
  String? _error;

  AppUser? get user => _user;
  bool get isAuthenticated => _user != null;
  UserRole? get selectedRole => _selectedRole ?? _user?.role;
  bool get isLoading => _loading;
  String? get error => _error;

  void selectRole(UserRole role) {
    _selectedRole = role;
    notifyListeners();
  }

  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await AuthService.instance.login(email: email, password: password, role: role);
      _selectedRole = role;
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _humanize(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerParent({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await AuthService.instance.registerParent(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      _selectedRole = UserRole.parent;
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _humanize(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await AuthService.instance.logout();
    _user = null;
    _selectedRole = null;
    notifyListeners();
  }

  Future<void> bootstrap() async {
    final token = await TokenStorage.instance.readAccessToken();
    if (token == null) return;
    // In real app: fetch current user. For mock mode, we skip auto-login.
  }

  String _humanize(Object e) {
    final msg = e.toString();
    if (msg.contains('NetworkException')) return 'Sin conexión a internet';
    if (msg.contains('Unauthorized') || msg.contains('401')) {
      return 'Correo o contraseña incorrectos';
    }
    return 'No pudimos completar la acción. Intenta de nuevo.';
  }
}
