import 'dart:math';
import '../core/config/env.dart';
import '../models/pickup_qr.dart';
import 'api_client.dart';

class QrService {
  QrService._();
  static final QrService instance = QrService._();

  final _rand = Random.secure();

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final buf = StringBuffer('SP-');
    for (var i = 0; i < 8; i++) {
      buf.write(chars[_rand.nextInt(chars.length)]);
    }
    return buf.toString();
  }

  /// Compute the expiry given the user selection.
  DateTime computeExpiry(QrExpiryPreset preset, {DateTime? customDateTime}) {
    final now = DateTime.now();
    return switch (preset) {
      QrExpiryPreset.oneHour => now.add(const Duration(hours: 1)),
      QrExpiryPreset.threeHours => now.add(const Duration(hours: 3)),
      QrExpiryPreset.today => DateTime(now.year, now.month, now.day, 23, 59, 59),
      QrExpiryPreset.custom => customDateTime ?? now.add(const Duration(hours: 1)),
    };
  }

  Future<PickupQr> generate({
    required String childId,
    required String childName,
    String? childPhotoUrl,
    String? childEmoji,
    required String pickupPersonName,
    String? pickupPersonRelation,
    String? pickupPersonPhotoUrl,
    String? pickupPersonEmoji,
    required bool delegated,
    required QrExpiryPreset expiry,
    DateTime? customExpiry,
    required bool oneTimeUse,
  }) async {
    final expiresAt = computeExpiry(expiry, customDateTime: customExpiry);
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));
      final code = _generateCode();
      return PickupQr(
        id: code,
        code: code,
        childId: childId,
        childName: childName,
        childPhotoUrl: childPhotoUrl,
        childEmoji: childEmoji,
        pickupPersonName: pickupPersonName,
        pickupPersonRelation: pickupPersonRelation,
        pickupPersonPhotoUrl: pickupPersonPhotoUrl,
        pickupPersonEmoji: pickupPersonEmoji,
        delegated: delegated,
        issuedAt: DateTime.now(),
        expiresAt: expiresAt,
        oneTimeUse: oneTimeUse,
        status: QrStatus.active,
      );
    }
    return ApiClient.instance.post(
      '/qr/generate',
      body: {
        'childId': childId,
        'pickupPersonName': pickupPersonName,
        'pickupPersonRelation': pickupPersonRelation,
        'delegated': delegated,
        'expiresAt': expiresAt.toUtc().toIso8601String(),
        'oneTimeUse': oneTimeUse,
      },
      parser: (data) => PickupQr.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Validate a scanned QR. Server side preferable; this falls back to local
  /// decode when running with mock data.
  Future<PickupQr> validate(String rawPayload) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 350));
      final decoded = PickupQr.tryDecode(rawPayload);
      if (decoded == null) {
        final epoch = DateTime.fromMillisecondsSinceEpoch(0);
        return PickupQr(
          id: '',
          code: '',
          childId: '',
          childName: '',
          pickupPersonName: '',
          issuedAt: epoch,
          expiresAt: epoch,
          oneTimeUse: false,
          status: QrStatus.invalid,
        );
      }
      if (decoded.isExpired) {
        return PickupQr(
          id: decoded.id,
          code: decoded.code,
          childId: decoded.childId,
          childName: decoded.childName,
          pickupPersonName: decoded.pickupPersonName,
          issuedAt: decoded.issuedAt,
          expiresAt: decoded.expiresAt,
          oneTimeUse: decoded.oneTimeUse,
          status: QrStatus.expired,
        );
      }
      return decoded;
    }
    return ApiClient.instance.post(
      '/qr/validate',
      body: {'payload': rawPayload},
      parser: (data) => PickupQr.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Teacher confirms the exit after a valid scan.
  Future<void> confirmExit({required String qrCode, required String teacherId}) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 350));
      return;
    }
    await ApiClient.instance.post(
      '/qr/$qrCode/confirm',
      body: {'teacherId': teacherId},
      parser: (_) => null,
    );
  }
}
