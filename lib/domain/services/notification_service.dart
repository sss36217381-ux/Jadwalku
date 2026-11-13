import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../data/models/schedule_model.dart';
import '../../core/utils/time_helper.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  /// Inisialisasi plugin notifikasi dan timezone
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const LinuxInitializationSettings linuxSettings =
          LinuxInitializationSettings(defaultActionName: 'Open notification');

      const WindowsInitializationSettings windowsSettings =
          WindowsInitializationSettings(
        appName: 'JadwalKu',
        appUserModelId: 'com.kelompok7.jadwalku',
        guid: 'c5061690-3490-4a86-89ec-9e236d93e1a0',
      );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
        macOS: iosSettings,
        linux: linuxSettings,
        windows: windowsSettings,
      );

      await _notificationsPlugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('Notification clicked: ${response.payload}');
        },
      );

      _isInitialized = true;
      debugPrint('NotificationService successfully initialized');
    } catch (e) {
      debugPrint('Warning: NotificationService init error: $e');
    }
  }

  /// Meminta izin notifikasi ke pengguna (terutama Android 13+ & iOS)
  Future<bool> requestPermissions() async {
    try {
      final androidImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        final granted =
            await androidImplementation.requestNotificationsPermission();
        return granted ?? false;
      }

      final iosImplementation =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      if (iosImplementation != null) {
        final granted = await iosImplementation.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    } catch (e) {
      debugPrint('Error requesting notification permissions: $e');
    }
    return true;
  }

  /// Menampilkan notifikasi uji coba langsung
  Future<void> showTestNotification({
    required String title,
    required String body,
  }) async {
    try {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'jadwalku_test_channel',
        'Pengingat Jadwal Kuliah',
        channelDescription: 'Saluran notifikasi pengingat perkuliahan JadwalKu',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.show(
        id: 999999,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('Error showing test notification: $e');
    }
  }

  /// Menjadwalkan pengingat kuliah mingguan
  Future<void> scheduleWeeklyClassReminder({
    required ScheduleModel schedule,
    required int reminderOffsetMinutes,
  }) async {
    if (!schedule.isNotificationEnabled) return;

    try {
      final parsedTime = TimeHelper.parseTimeOfDay(schedule.startTime);
      final id = _generateNotificationId(schedule.id);

      final nextInstance = _nextInstanceOfDayAndTime(
        schedule.dayOfWeek,
        parsedTime.hour,
        parsedTime.minute,
        reminderOffsetMinutes,
      );

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'jadwalku_reminders_channel',
        'Jadwal Kuliah Mingguan',
        channelDescription: 'Pengingat otomatis jadwal kuliah JadwalKu',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      );

      await _notificationsPlugin.zonedSchedule(
        id: id,
        title: 'Pengingat Kuliah: ${schedule.courseName}',
        body:
            'Kelas akan dimulai dalam $reminderOffsetMinutes menit (${schedule.startTime} WIB) di ${schedule.room}.',
        scheduledDate: nextInstance,
        notificationDetails: platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );

      debugPrint(
          'Scheduled reminder for ${schedule.courseName} at $nextInstance (ID: $id)');
    } catch (e) {
      debugPrint('Error scheduling reminder: $e');
    }
  }

  /// Membatalkan notifikasi untuk jadwal tertentu
  Future<void> cancelScheduleNotification(String scheduleId) async {
    try {
      final id = _generateNotificationId(scheduleId);
      await _notificationsPlugin.cancel(id: id);
    } catch (e) {
      debugPrint('Error canceling notification: $e');
    }
  }

  /// Membatalkan seluruh jadwal notifikasi
  Future<void> cancelAllNotifications() async {
    try {
      await _notificationsPlugin.cancelAll();
    } catch (e) {
      debugPrint('Error canceling all notifications: $e');
    }
  }

  /// Menghitung waktu DateTime berikutnya untuk hari dan jam yang ditentukan dikurangi offset
  tz.TZDateTime _nextInstanceOfDayAndTime(
    int dayOfWeek,
    int hour,
    int minute,
    int reminderOffset,
  ) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    ).subtract(Duration(minutes: reminderOffset));

    // Sesuaikan hari ke target dayOfWeek (1 = Monday / Senin s.d. 7 = Sunday / Minggu)
    while (scheduledDate.weekday != dayOfWeek || scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  int _generateNotificationId(String stringId) {
    return stringId.hashCode.abs() % 100000;
  }
}
