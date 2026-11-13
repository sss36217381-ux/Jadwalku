import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/time_helper.dart';
import '../../data/datasources/schedule_local_storage.dart';
import '../../data/models/attendance_model.dart';
import '../../data/models/schedule_model.dart';

class AttendanceProvider extends ChangeNotifier {
  final ScheduleLocalStorage _localStorage;
  List<AttendanceModel> _records = [];

  AttendanceProvider(this._localStorage) {
    loadRecords();
  }

  List<AttendanceModel> get records => _records;

  void loadRecords() {
    _records = _localStorage.getAttendanceRecords();
    notifyListeners();
  }

  /// Total akumulasi poin kedisiplinan
  int get totalPoints {
    return _records.fold(0, (sum, item) => sum + item.points);
  }

  /// Total presensi bintang lima
  int get fiveStarCount {
    return _records.where((item) => item.stars >= 5).length;
  }

  /// Total kehadiran tepat waktu
  int get onTimeCount {
    return _records.where((item) => item.isOnTime).length;
  }

  /// Total seluruh presensi
  int get totalCount => _records.length;

  /// Tingkat kedisiplinan dalam persentase
  int get punctualityPercentage {
    if (_records.isEmpty) return 100;
    return ((onTimeCount / _records.length) * 100).round();
  }

  /// Gelar / Badge apresiasi kedisiplinan mahasiswa
  String get rankTitle {
    final pts = totalPoints;
    if (pts >= 1000) return 'Legenda Disiplin 🏆';
    if (pts >= 500) return 'Mahasiswa Bintang Lima ⭐';
    if (pts >= 300) return 'Teladan Tepat Waktu 🌟';
    if (pts >= 100) return 'Bintang Disiplin ✨';
    return 'Pemula Tepat Waktu 🌱';
  }

  /// Format tanggal hari ini: YYYY-MM-DD
  String get todayDateString {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  /// Cek apakah mata kuliah sudah dipresensi hari ini
  bool isCheckedInToday(String scheduleId) {
    final today = todayDateString;
    return _records.any(
      (r) => r.scheduleId == scheduleId && r.date == today,
    );
  }

  /// Ambil riwayat presensi hari ini untuk mata kuliah tertentu
  AttendanceModel? getTodayAttendance(String scheduleId) {
    final today = todayDateString;
    final index = _records.indexWhere(
      (r) => r.scheduleId == scheduleId && r.date == today,
    );
    if (index != -1) return _records[index];
    return null;
  }

  /// Melakukan presensi masuk tepat waktu (Mendapatkan Bintang 5 dan Poin)
  Future<AttendanceModel> checkInOnTime({
    required ScheduleModel schedule,
    bool forceOnTime = true,
  }) async {
    final today = todayDateString;
    final nowTime = TimeHelper.formatTimeOfDay(TimeOfDay.now());

    // Evaluasi ketepatan waktu
    bool isOnTime = true;
    if (!forceOnTime) {
      final nowMinutes = TimeHelper.timeToMinutes(TimeOfDay.now());
      final startMinutes = TimeHelper.timeToMinutes(
        TimeHelper.parseTimeOfDay(schedule.startTime),
      );
      // Tepat waktu jika sebelum kelas atau toleransi 15 menit awal kelas
      isOnTime = nowMinutes <= (startMinutes + 15);
    }

    final int stars = isOnTime ? AppConstants.onTimeStars : 3;
    final int points = isOnTime ? AppConstants.onTimePoints : 30;

    final newRecord = AttendanceModel(
      id: 'att_${DateTime.now().millisecondsSinceEpoch}',
      scheduleId: schedule.id,
      courseName: schedule.courseName,
      date: today,
      checkInTime: nowTime,
      isOnTime: isOnTime,
      stars: stars,
      points: points,
      note: isOnTime ? 'Masuk tepat waktu (Bintang 5)' : 'Masuk terlambat',
    );

    // Update jika sebelumnya sudah ada entri hari ini
    _records.removeWhere(
      (r) => r.scheduleId == schedule.id && r.date == today,
    );
    _records.insert(0, newRecord);

    await _localStorage.saveAttendanceRecords(_records);
    notifyListeners();

    return newRecord;
  }

  /// Reset semua data presensi
  Future<void> clearRecords() async {
    _records = [];
    await _localStorage.saveAttendanceRecords([]);
    notifyListeners();
  }
}

