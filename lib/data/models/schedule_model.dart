import 'dart:convert';

/// Model data jadwal perkuliahan sesuai spesifikasi teknis JadwalKu
class ScheduleModel {
  final String id;
  final String courseName;
  final int dayOfWeek; // 1 = Senin s.d. 7 = Minggu
  final String startTime; // "HH:mm" misal "08:00"
  final String endTime; // "HH:mm" misal "10:30"
  final String? lecturer;
  final String room;
  final bool isNotificationEnabled;
  final int colorIndex; // Index untuk variasi warna pastel (0 - 6)

  const ScheduleModel({
    required this.id,
    required this.courseName,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.lecturer,
    required this.room,
    this.isNotificationEnabled = true,
    this.colorIndex = 0,
  });

  ScheduleModel copyWith({
    String? id,
    String? courseName,
    int? dayOfWeek,
    String? startTime,
    String? endTime,
    String? lecturer,
    String? room,
    bool? isNotificationEnabled,
    int? colorIndex,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      courseName: courseName ?? this.courseName,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      lecturer: lecturer ?? this.lecturer,
      room: room ?? this.room,
      isNotificationEnabled:
          isNotificationEnabled ?? this.isNotificationEnabled,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseName': courseName,
      'dayOfWeek': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
      'lecturer': lecturer,
      'room': room,
      'isNotificationEnabled': isNotificationEnabled,
      'colorIndex': colorIndex,
    };
  }

  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      id: map['id'] as String,
      courseName: map['courseName'] as String,
      dayOfWeek: map['dayOfWeek'] as int,
      startTime: map['startTime'] as String,
      endTime: map['endTime'] as String,
      lecturer: map['lecturer'] as String?,
      room: map['room'] as String,
      isNotificationEnabled: map['isNotificationEnabled'] as bool? ?? true,
      colorIndex: map['colorIndex'] as int? ?? 0,
    );
  }

  String toJson() => json.encode(toMap());

  factory ScheduleModel.fromJson(String source) =>
      ScheduleModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScheduleModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
