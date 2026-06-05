class NotificationPrefs {
  final bool qrUsed;
  final bool delegationUsed;
  final bool qrAboutToExpire;
  final bool emergencyAlerts;

  const NotificationPrefs({
    this.qrUsed = true,
    this.delegationUsed = true,
    this.qrAboutToExpire = false,
    this.emergencyAlerts = true,
  });

  NotificationPrefs copyWith({
    bool? qrUsed,
    bool? delegationUsed,
    bool? qrAboutToExpire,
    bool? emergencyAlerts,
  }) =>
      NotificationPrefs(
        qrUsed: qrUsed ?? this.qrUsed,
        delegationUsed: delegationUsed ?? this.delegationUsed,
        qrAboutToExpire: qrAboutToExpire ?? this.qrAboutToExpire,
        emergencyAlerts: emergencyAlerts ?? this.emergencyAlerts,
      );

  Map<String, dynamic> toJson() => {
        'qrUsed': qrUsed,
        'delegationUsed': delegationUsed,
        'qrAboutToExpire': qrAboutToExpire,
        'emergencyAlerts': emergencyAlerts,
      };

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) => NotificationPrefs(
        qrUsed: json['qrUsed'] as bool? ?? true,
        delegationUsed: json['delegationUsed'] as bool? ?? true,
        qrAboutToExpire: json['qrAboutToExpire'] as bool? ?? false,
        emergencyAlerts: json['emergencyAlerts'] as bool? ?? true,
      );
}
