import 'package:flutter/material.dart';
import '../../core/utils/time_helper.dart';
import '../../data/models/schedule_model.dart';
import '../../data/repositories/schedule_repository.dart';
import '../../domain/services/notification_service.dart';

class ScheduleProvider extends ChangeNotifier {
  final ScheduleRepository _repository;
  final NotificationService _notificationService;

  List<ScheduleModel> _allSchedules = [];
  int _selectedDay = TimeHelper.currentDayOfWeek;
  String _searchQuery = '';
  bool _isLoading = false;

  ScheduleProvider(this._repository, this._notificationService) {
    loadSchedules();
  }

  List<ScheduleModel> get allSchedules => _allSchedules;
  int get selectedDay => _selectedDay;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  /// Daftar jadwal sesuai hari yang dipilih dan query pencarian
  List<ScheduleModel> get schedulesForSelectedDay {
    return _allSchedules.where((s) {
      final matchesDay = s.dayOfWeek == _selectedDay;
      if (!matchesDay) return false;
      if (_searchQuery.trim().isEmpty) return true;
      final query = _searchQuery.toLowerCase();
      final matchesCourse = s.courseName.toLowerCase().contains(query);
      final matchesLecturer = s.lecturer?.toLowerCase().contains(query) ?? false;
      final matchesRoom = s.room.toLowerCase().contains(query);
      return matchesCourse || matchesLecturer || matchesRoom;
    }).toList();
  }

  /// Total jadwal untuk hari tertentu
  int countForDay(int day) {
    return _allSchedules.where((s) => s.dayOfWeek == day).length;
  }

  /// Total seluruh jadwal perkuliahan
  int get totalCoursesCount => _allSchedules.length;

  /// Daftar jadwal untuk hari ini (sesuai kalender nyata)
  List<ScheduleModel> get todaySchedules {
    final today = TimeHelper.currentDayOfWeek;
    return _allSchedules.where((s) => s.dayOfWeek == today).toList();
  }

  /// Memuat jadwal dari repository
  void loadSchedules() {
    _isLoading = true;
    _allSchedules = _repository.getAllSchedules();
    _isLoading = false;
    notifyListeners();
  }

  /// Mengganti hari yang sedang aktif dilihat (Senin - Minggu)
  void selectDay(int day) {
    if (_selectedDay != day) {
      _selectedDay = day;
      notifyListeners();
    }
  }

  /// Mengubah kata kunci pencarian
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Menambah jadwal baru
  Future<void> addSchedule({
    required ScheduleModel schedule,
    required int reminderOffset,
    required bool globalNotificationEnabled,
  }) async {
    await _repository.addSchedule(schedule);
    _allSchedules = _repository.getAllSchedules();
    notifyListeners();

    if (globalNotificationEnabled && schedule.isNotificationEnabled) {
      await _notificationService.scheduleWeeklyClassReminder(
        schedule: schedule,
        reminderOffsetMinutes: reminderOffset,
      );
    }
  }

  /// Memperbarui jadwal
  Future<void> updateSchedule({
    required ScheduleModel schedule,
    required int reminderOffset,
    required bool globalNotificationEnabled,
  }) async {
    await _repository.updateSchedule(schedule);
    _allSchedules = _repository.getAllSchedules();
    notifyListeners();

    // Reset notifikasi yang lama
    await _notificationService.cancelScheduleNotification(schedule.id);
    if (globalNotificationEnabled && schedule.isNotificationEnabled) {
      await _notificationService.scheduleWeeklyClassReminder(
        schedule: schedule,
        reminderOffsetMinutes: reminderOffset,
      );
    }
  }

  /// Menghapus jadwal
  Future<void> deleteSchedule(String id) async {
    await _notificationService.cancelScheduleNotification(id);
    await _repository.deleteSchedule(id);
    _allSchedules = _repository.getAllSchedules();
    notifyListeners();
  }

  /// Toggle notifikasi untuk mata kuliah spesifik
  Future<void> toggleScheduleNotification({
    required ScheduleModel schedule,
    required bool isEnabled,
    required int reminderOffset,
    required bool globalNotificationEnabled,
  }) async {
    await _repository.toggleScheduleNotification(schedule.id, isEnabled);
    _allSchedules = _repository.getAllSchedules();
    notifyListeners();

    if (isEnabled && globalNotificationEnabled) {
      await _notificationService.scheduleWeeklyClassReminder(
        schedule: schedule.copyWith(isNotificationEnabled: true),
        reminderOffsetMinutes: reminderOffset,
      );
    } else {
      await _notificationService.cancelScheduleNotification(schedule.id);
    }
  }

  /// Menjadwalkan ulang seluruh jadwal jika pengaturan global berubah
  Future<void> rescheduleAll({
    required int reminderOffset,
    required bool globalNotificationEnabled,
  }) async {
    await _notificationService.cancelAllNotifications();
    if (globalNotificationEnabled) {
      for (final s in _allSchedules) {
        if (s.isNotificationEnabled) {
          await _notificationService.scheduleWeeklyClassReminder(
            schedule: s,
            reminderOffsetMinutes: reminderOffset,
          );
        }
      }
    }
  }
}
