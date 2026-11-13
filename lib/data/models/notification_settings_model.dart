import 'dart:convert';

/// Model preferensi pengaturan notifikasi pengingat JadwalKu
class NotificationSettingsModel {
  final bool isEnabled;
  final int reminderOffset; // Waktu pengingat sebelum kelas (5, 10, atau 15 menit)

  const NotificationSettingsModel({
    this.isEnabled = true,
    this.reminderOffset = 10,
  });

  NotificationSettingsModel copyWith({
    bool? isEnabled,
    int? reminderOffset,
  }) {
    return NotificationSettingsModel(
      isEnabled: isEnabled ?? this.isEnabled,
      reminderOffset: reminderOffset ?? this.reminderOffset,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'isEnabled': isEnabled,
      'reminderOffset': reminderOffset,
    };
  }

  factory NotificationSettingsModel.fromMap(Map<String, dynamic> map) {
    return NotificationSettingsModel(
      isEnabled: map['isEnabled'] as bool? ?? true,
      reminderOffset: map['reminderOffset'] as int? ?? 10,
    );
  }

  String toJson() => json.encode(toMap());

  factory NotificationSettingsModel.fromJson(String source) =>
      NotificationSettingsModel.fromMap(
          json.decode(source) as Map<String, dynamic>);
}
