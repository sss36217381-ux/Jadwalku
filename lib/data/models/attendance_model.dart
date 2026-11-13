import 'dart:convert';

class AttendanceModel {
  final String id;
  final String scheduleId;
  final String courseName;
  final String date; // Format: YYYY-MM-DD
  final String checkInTime; // Format: HH:mm
  final bool isOnTime;
  final int stars; // 5 untuk masuk tepat waktu
  final int points; // 100 poin untuk masuk tepat waktu
  final String? note;

  const AttendanceModel({
    required this.id,
    required this.scheduleId,
    required this.courseName,
    required this.date,
    required this.checkInTime,
    this.isOnTime = true,
    this.stars = 5,
    this.points = 100,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'scheduleId': scheduleId,
      'courseName': courseName,
      'date': date,
      'checkInTime': checkInTime,
      'isOnTime': isOnTime,
      'stars': stars,
      'points': points,
      'note': note,
    };
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'] as String? ?? '',
      scheduleId: map['scheduleId'] as String? ?? '',
      courseName: map['courseName'] as String? ?? '',
      date: map['date'] as String? ?? '',
      checkInTime: map['checkInTime'] as String? ?? '',
      isOnTime: map['isOnTime'] as bool? ?? true,
      stars: map['stars'] as int? ?? 5,
      points: map['points'] as int? ?? 100,
      note: map['note'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory AttendanceModel.fromJson(String source) =>
      AttendanceModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

