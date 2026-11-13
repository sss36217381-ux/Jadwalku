import 'package:flutter/material.dart';
import '../../data/models/notification_settings_model.dart';
import '../../data/repositories/schedule_repository.dart';
import '../../domain/services/notification_service.dart';

class SettingsProvider extends ChangeNotifier {
  final ScheduleRepository _repository;
  final NotificationService _notificationService;

  NotificationSettingsModel _settings = const NotificationSettingsModel();
  bool _isLoading = false;

  SettingsProvider(this._repository, this._notificationService) {
    loadSettings();
  }

  NotificationSettingsModel get settings => _settings;
  bool get isEnabled => _settings.isEnabled;
  int get reminderOffset => _settings.reminderOffset;
  bool get isLoading => _isLoading;

  void loadSettings() {
    _isLoading = true;
    _settings = _repository.getSettings();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateSettings(NotificationSettingsModel newSettings) async {
    _settings = newSettings;
    await _repository.updateSettings(newSettings);
    notifyListeners();

    if (!_settings.isEnabled) {
      await _notificationService.cancelAllNotifications();
    }
  }

  Future<void> toggleEnabled(bool enabled) async {
    final updated = _settings.copyWith(isEnabled: enabled);
    await updateSettings(updated);
  }

  Future<void> setReminderOffset(int minutes) async {
    final updated = _settings.copyWith(reminderOffset: minutes);
    await updateSettings(updated);
  }

  Future<void> triggerTestNotification() async {
    await _notificationService.showTestNotification(
      title: 'Uji Coba Pengingat JadwalKu',
      body:
          'Notifikasi berfungsi! Anda akan diingatkan ${_settings.reminderOffset} menit sebelum jadwal dimulai.',
    );
  }
}
