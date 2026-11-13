import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../models/schedule_model.dart';
import '../models/notification_settings_model.dart';
import '../models/attendance_model.dart';

class ScheduleLocalStorage {
  final SharedPreferences _prefs;

  ScheduleLocalStorage(this._prefs);

  /// Inisialisasi awal & seed data sampel jika aplikasi baru pertama kali dibuka
  Future<void> initFirstRunSeed() async {
    final isFirstRun = _prefs.getBool(AppConstants.prefsFirstRunKey) ?? true;
    if (isFirstRun) {
      final initialSchedules = _getInitialDummySchedules();
      await saveSchedules(initialSchedules);
      await saveSettings(const NotificationSettingsModel(
        isEnabled: true,
        reminderOffset: 10,
      ));
      await _prefs.setBool(AppConstants.prefsFirstRunKey, false);
    }
  }

  /// Ambil semua jadwal dari penyimpanan lokal
  List<ScheduleModel> getSchedules() {
    final jsonString = _prefs.getString(AppConstants.prefsScheduleKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> decoded = json.decode(jsonString);
      return decoded
          .map((item) => ScheduleModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Simpan daftar jadwal ke penyimpanan lokal
  Future<bool> saveSchedules(List<ScheduleModel> schedules) async {
    final encoded = json.encode(schedules.map((s) => s.toMap()).toList());
    return await _prefs.setString(AppConstants.prefsScheduleKey, encoded);
  }

  /// Ambil pengaturan notifikasi
  NotificationSettingsModel getSettings() {
    final jsonString = _prefs.getString(AppConstants.prefsSettingsKey);
    if (jsonString == null || jsonString.isEmpty) {
      return const NotificationSettingsModel();
    }
    try {
      return NotificationSettingsModel.fromJson(jsonString);
    } catch (_) {
      return const NotificationSettingsModel();
    }
  }

  /// Simpan pengaturan notifikasi
  Future<bool> saveSettings(NotificationSettingsModel settings) async {
    return await _prefs.setString(
      AppConstants.prefsSettingsKey,
      settings.toJson(),
    );
  }

  /// Ambil riwayat presensi kehadiran
  List<AttendanceModel> getAttendanceRecords() {
    final jsonString = _prefs.getString(AppConstants.prefsAttendanceKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> decoded = json.decode(jsonString);
      return decoded
          .map((item) => AttendanceModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Simpan daftar presensi kehadiran
  Future<bool> saveAttendanceRecords(List<AttendanceModel> records) async {
    final encoded = json.encode(records.map((r) => r.toMap()).toList());
    return await _prefs.setString(AppConstants.prefsAttendanceKey, encoded);
  }

  /// Jadwal bawaan untuk demo awal mahasiswa
  List<ScheduleModel> _getInitialDummySchedules() {
    return const [
      ScheduleModel(
        id: 'init-1',
        courseName: 'Pemrograman Mobile',
        dayOfWeek: 1, // Senin
        startTime: '08:00',
        endTime: '10:30',
        lecturer: 'Dr. Ahmad Fauzi, M.Kom',
        room: 'Lab Komputer 3',
        isNotificationEnabled: true,
        colorIndex: 0,
      ),
      ScheduleModel(
        id: 'init-2',
        courseName: 'Basis Data Lanjut',
        dayOfWeek: 1, // Senin
        startTime: '13:00',
        endTime: '15:30',
        lecturer: 'Siti Rahmawati, S.T., M.T',
        room: 'Gedung B - Ruang 204',
        isNotificationEnabled: true,
        colorIndex: 2,
      ),
      ScheduleModel(
        id: 'init-3',
        courseName: 'Rekayasa Perangkat Lunak',
        dayOfWeek: 2, // Selasa
        startTime: '09:30',
        endTime: '12:00',
        lecturer: 'Budi Santoso, M.Cs',
        room: 'Gedung A - Ruang 301',
        isNotificationEnabled: true,
        colorIndex: 1,
      ),
      ScheduleModel(
        id: 'init-4',
        courseName: 'Jaringan Komputer',
        dayOfWeek: 3, // Rabu
        startTime: '08:00',
        endTime: '10:30',
        lecturer: 'Ir. Hendra Gunawan, M.T',
        room: 'Lab Jaringan',
        isNotificationEnabled: true,
        colorIndex: 3,
      ),
      ScheduleModel(
        id: 'init-5',
        courseName: 'Kecerdasan Buatan',
        dayOfWeek: 4, // Kamis
        startTime: '10:00',
        endTime: '12:30',
        lecturer: 'Prof. Diana Lestari, Ph.D',
        room: 'Auditorium 2',
        isNotificationEnabled: true,
        colorIndex: 4,
      ),
      ScheduleModel(
        id: 'init-6',
        courseName: 'Etika Profesi & Kewirausahaan',
        dayOfWeek: 5, // Jumat
        startTime: '08:30',
        endTime: '11:00',
        lecturer: 'Nurul Hidayati, S.E., M.M',
        room: 'Gedung C - Ruang 102',
        isNotificationEnabled: true,
        colorIndex: 5,
      ),
    ];
  }
}
