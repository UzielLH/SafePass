/// Validators used by every form across the app.
/// Return null if valid, or a localized message if invalid.
class Validators {
  Validators._();

  static const String _required = 'Este campo es obligatorio';

  static String? requiredField(String? value, [String? msg]) {
    if (value == null || value.trim().isEmpty) return msg ?? _required;
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return _required;
    final v = value.trim();
    final re = RegExp(r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$');
    if (!re.hasMatch(v)) return 'Correo no válido';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return _required;
    if (value.length < 8) return 'Mínimo 8 caracteres';
    if (!RegExp(r'[A-Za-z]').hasMatch(value)) return 'Debe incluir al menos una letra';
    if (!RegExp(r'\d').hasMatch(value)) return 'Debe incluir al menos un número';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return _required;
    if (value != original) return 'Las contraseñas no coinciden';
    return null;
  }

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) return _required;
    if (value.trim().length < 3) return 'Mínimo 3 caracteres';
    if (!RegExp(r"^[A-Za-zÁÉÍÓÚÜáéíóúüÑñ\s'-]+$").hasMatch(value.trim())) {
      return 'Sólo letras y espacios';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return _required;
    final cleaned = value.replaceAll(RegExp(r'[\s\-()+]'), '');
    if (cleaned.length < 10) return 'Teléfono mínimo 10 dígitos';
    if (!RegExp(r'^\d+$').hasMatch(cleaned)) return 'Sólo dígitos';
    return null;
  }

  static String? optionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return phone(value);
  }

  static String? grade(String? value) {
    if (value == null || value.trim().isEmpty) return _required;
    return null;
  }

  static String? search(String? value) => null; // search is always optional
}
