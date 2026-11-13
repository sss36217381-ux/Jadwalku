import '../datasources/schedule_local_storage.dart';
import '../models/schedule_model.dart';
import '../models/notification_settings_model.dart';

abstract class ScheduleRepository {
  List<ScheduleModel> getAllSchedules();
  List<ScheduleModel> getSchedulesByDay(int dayOfWeek);
  Future<void> addSchedule(ScheduleModel schedule);
  Future<void> updateSchedule(ScheduleModel schedule);
  Future<void> deleteSchedule(String id);
  NotificationSettingsModel getSettings();
  Future<void> updateSettings(NotificationSettingsModel settings);
  Future<void> toggleScheduleNotification(String id, bool isEnabled);
}

class ScheduleRepositoryImpl implements ScheduleRepository {
  final ScheduleLocalStorage _localStorage;

  ScheduleRepositoryImpl(this._localStorage);

  @override
  List<ScheduleModel> getAllSchedules() {
    final list = _localStorage.getSchedules();
    // Urutkan berdasarkan hari (1-7) kemudian jam mulai
    list.sort((a, b) {
      if (a.dayOfWeek != b.dayOfWeek) {
        return a.dayOfWeek.compareTo(b.dayOfWeek);
      }
      return a.startTime.compareTo(b.startTime);
    });
    return list;
  }

  @override
  List<ScheduleModel> getSchedulesByDay(int dayOfWeek) {
    final all = getAllSchedules();
    return all.where((s) => s.dayOfWeek == dayOfWeek).toList();
  }

  @override
  Future<void> addSchedule(ScheduleModel schedule) async {
    final current = _localStorage.getSchedules();
    current.add(schedule);
    await _localStorage.saveSchedules(current);
  }

  @override
  Future<void> updateSchedule(ScheduleModel schedule) async {
    final current = _localStorage.getSchedules();
    final index = current.indexWhere((s) => s.id == schedule.id);
    if (index != -1) {
      current[index] = schedule;
      await _localStorage.saveSchedules(current);
    }
  }

  @override
  Future<void> deleteSchedule(String id) async {
    final current = _localStorage.getSchedules();
    current.removeWhere((s) => s.id == id);
    await _localStorage.saveSchedules(current);
  }

  @override
  NotificationSettingsModel getSettings() {
    return _localStorage.getSettings();
  }

  @override
  Future<void> updateSettings(NotificationSettingsModel settings) async {
    await _localStorage.saveSettings(settings);
  }

  @override
  Future<void> toggleScheduleNotification(String id, bool isEnabled) async {
    final current = _localStorage.getSchedules();
    final index = current.indexWhere((s) => s.id == id);
    if (index != -1) {
      current[index] = current[index].copyWith(isNotificationEnabled: isEnabled);
      await _localStorage.saveSchedules(current);
    }
  }
}
