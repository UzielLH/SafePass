import 'package:intl/intl.dart';

/// Date/time and duration formatters used across the app.
class Formatters {
  Formatters._();

  static String hourMinute(DateTime dt) => DateFormat.Hm('es_MX').format(dt);
  static String shortDate(DateTime dt) => DateFormat('EEE d MMM', 'es_MX').format(dt);
  static String fullDate(DateTime dt) => DateFormat("EEEE, d 'de' MMMM", 'es_MX').format(dt);
  static String dateTimeLog(DateTime dt) =>
      "${DateFormat("EEEE d MMM", 'es_MX').format(dt)} a las ${DateFormat.Hm('es_MX').format(dt)} hrs";

  /// Returns relative label for a pickup history group:
  /// "Hoy", "Ayer", or "Lun 2 Jun".
  static String relativeGroup(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Ayer';
    return shortDate(dt);
  }

  /// Human-readable countdown e.g. "2h 34m", "45m", "30s".
  static String countdown(Duration d) {
    if (d.isNegative || d == Duration.zero) return '0m';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    if (m > 0) return '${m}m';
    return '${s}s';
  }

  /// Mask phone for display preserving last 4 digits.
  static String maskPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length < 4) return phone;
    final last4 = cleaned.substring(cleaned.length - 4);
    return '+•• ••• ••• $last4';
  }
}
