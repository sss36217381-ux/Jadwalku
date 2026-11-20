 import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jadwalku/core/utils/time_helper.dart';
import 'package:jadwalku/data/datasources/schedule_local_storage.dart';
import 'package:jadwalku/data/models/attendance_model.dart';
import 'package:jadwalku/data/models/schedule_model.dart';
import 'package:jadwalku/data/models/notification_settings_model.dart';
import 'package:jadwalku/data/repositories/schedule_repository.dart';
import 'package:jadwalku/presentation/providers/attendance_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TimeHelper Tests', () {
    test('formatTimeOfDay formats correctly to HH:mm', () {
      const time = TimeOfDay(hour: 8, minute: 5);
      expect(TimeHelper.formatTimeOfDay(time), '08:05');
    });

    test('parseTimeOfDay parses valid HH:mm string', () {
      final time = TimeHelper.parseTimeOfDay('14:30');
      expect(time.hour, 14);
      expect(time.minute, 30);
    });

    test('isStartBeforeEnd validates chronological order', () {
      const start = TimeOfDay(hour: 8, minute: 0);
      const end = TimeOfDay(hour: 10, minute: 30);
      expect(TimeHelper.isStartBeforeEnd(start, end), isTrue);
      expect(TimeHelper.isStartBeforeEnd(end, start), isFalse);
    });

    test('getDayName returns correct Indonesian names', () {
      expect(TimeHelper.getDayName(1), 'Senin');
      expect(TimeHelper.getDayName(5), 'Jumat');
      expect(TimeHelper.getDayName(7), 'Minggu');
    });
  });

  group('ScheduleModel Tests', () {
    test('Model serializes and deserializes cleanly', () {
      const schedule = ScheduleModel(
        id: 'test-1',
        courseName: 'Pemrograman Mobile',
        dayOfWeek: 1,
        startTime: '08:00',
        endTime: '10:30',
        lecturer: 'Dosen Pengampu',
        room: 'Lab 1',
        isNotificationEnabled: true,
        colorIndex: 0,
      );

      final map = schedule.toMap();
      final fromMap = ScheduleModel.fromMap(map);

      expect(fromMap.id, schedule.id);
      expect(fromMap.courseName, schedule.courseName);
      expect(fromMap.startTime, schedule.startTime);
      expect(fromMap.endTime, schedule.endTime);
      expect(fromMap.room, schedule.room);
    });
  });

  group('ScheduleRepository CRUD Tests', () {
    late ScheduleLocalStorage localStorage;
    late ScheduleRepository repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      localStorage = ScheduleLocalStorage(prefs);
      repository = ScheduleRepositoryImpl(localStorage);
    });

    test('Add, Retrieve, and Filter Schedules by Day', () async {
      const s1 = ScheduleModel(
        id: 's1',
        courseName: 'Basis Data',
        dayOfWeek: 1, // Senin
        startTime: '08:00',
        endTime: '10:00',
        room: 'Ruang 101',
      );

      const s2 = ScheduleModel(
        id: 's2',
        courseName: 'Algoritma',
        dayOfWeek: 2, // Selasa
        startTime: '10:00',
        endTime: '12:00',
        room: 'Ruang 102',
      );

      await repository.addSchedule(s1);
      await repository.addSchedule(s2);

      final all = repository.getAllSchedules();
      expect(all.length, 2);

      final mondayClasses = repository.getSchedulesByDay(1);
      expect(mondayClasses.length, 1);
      expect(mondayClasses.first.courseName, 'Basis Data');

      final tuesdayClasses = repository.getSchedulesByDay(2);
      expect(tuesdayClasses.length, 1);
      expect(tuesdayClasses.first.courseName, 'Algoritma');
    });

    test('Update and Delete Schedule', () async {
      const s1 = ScheduleModel(
        id: 's1',
        courseName: 'Basis Data',
        dayOfWeek: 1,
        startTime: '08:00',
        endTime: '10:00',
        room: 'Ruang 101',
      );

      await repository.addSchedule(s1);

      // Update room
      final updated = s1.copyWith(room: 'Lab Komputer Baru');
      await repository.updateSchedule(updated);

      final fetched = repository.getAllSchedules().first;
      expect(fetched.room, 'Lab Komputer Baru');

      // Delete
      await repository.deleteSchedule('s1');
      expect(repository.getAllSchedules().isEmpty, isTrue);
    });

    test('Update and retrieve Notification Settings', () async {
      const newSettings = NotificationSettingsModel(
        isEnabled: false,
        reminderOffset: 15,
      );

      await repository.updateSettings(newSettings);
      final retrieved = repository.getSettings();

      expect(retrieved.isEnabled, isFalse);
      expect(retrieved.reminderOffset, 15);
    });
  });

  group('Attendance & 5-Star Points Gamification Tests', () {
    late ScheduleLocalStorage localStorage;
    late AttendanceProvider attendanceProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      localStorage = ScheduleLocalStorage(prefs);
      attendanceProvider = AttendanceProvider(localStorage);
    });

    test('AttendanceModel serialization and deserialization', () {
      const model = AttendanceModel(
        id: 'att-1',
        scheduleId: 'sched-1',
        courseName: 'Pemrograman Mobile',
        date: '2026-10-30',
        checkInTime: '08:00',
        isOnTime: true,
        stars: 5,
        points: 100,
        note: 'Masuk tepat waktu (Bintang 5)',
      );

      final map = model.toMap();
      final fromMap = AttendanceModel.fromMap(map);

      expect(fromMap.id, 'att-1');
      expect(fromMap.stars, 5);
      expect(fromMap.points, 100);
      expect(fromMap.isOnTime, isTrue);
      expect(fromMap.courseName, 'Pemrograman Mobile');
    });

    test('Check-in on time awards 5 stars and 100 points', () async {
      const schedule = ScheduleModel(
        id: 's-mobile',
        courseName: 'Pemrograman Mobile',
        dayOfWeek: 1,
        startTime: '08:00',
        endTime: '10:30',
        room: 'Lab 3',
      );

      expect(attendanceProvider.totalPoints, 0);
      expect(attendanceProvider.fiveStarCount, 0);
      expect(attendanceProvider.isCheckedInToday('s-mobile'), isFalse);

      final record = await attendanceProvider.checkInOnTime(
        schedule: schedule,
        forceOnTime: true,
      );

      expect(record.stars, 5);
      expect(record.points, 100);
      expect(record.isOnTime, isTrue);

      expect(attendanceProvider.totalPoints, 100);
      expect(attendanceProvider.fiveStarCount, 1);
      expect(attendanceProvider.onTimeCount, 1);
      expect(attendanceProvider.isCheckedInToday('s-mobile'), isTrue);
      expect(attendanceProvider.punctualityPercentage, 100);
      expect(attendanceProvider.rankTitle, contains('Disiplin'));
    });

    test('Multiple on-time check-ins accumulate points and stars', () async {
      const s1 = ScheduleModel(
        id: 's1',
        courseName: 'Basis Data',
        dayOfWeek: 1,
        startTime: '08:00',
        endTime: '10:00',
        room: 'R101',
      );

      const s2 = ScheduleModel(
        id: 's2',
        courseName: 'Jaringan Komputer',
        dayOfWeek: 1,
        startTime: '10:00',
        endTime: '12:00',
        room: 'R102',
      );

      await attendanceProvider.checkInOnTime(schedule: s1, forceOnTime: true);
      await attendanceProvider.checkInOnTime(schedule: s2, forceOnTime: true);

      expect(attendanceProvider.totalPoints, 200);
      expect(attendanceProvider.fiveStarCount, 2);
      expect(attendanceProvider.records.length, 2);
    });
  });
}
