import 'package:flutter_test/flutter_test.dart';
import 'package:jadwalku/core/constants/app_constants.dart';
import 'package:jadwalku/data/datasources/schedule_local_storage.dart';
import 'package:jadwalku/data/models/schedule_model.dart';
import 'package:jadwalku/data/repositories/schedule_repository.dart';
import 'package:jadwalku/domain/services/notification_service.dart';
import 'package:jadwalku/presentation/providers/attendance_provider.dart';
import 'package:jadwalku/presentation/providers/schedule_provider.dart';
import 'package:jadwalku/presentation/screens/profile_screen.dart';
import 'package:jadwalku/presentation/screens/splash_screen.dart';
import 'package:jadwalku/presentation/widgets/day_selector_bar.dart';
import 'package:jadwalku/presentation/widgets/schedule_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('JadwalKu splash screen smoke test', (WidgetTester tester) async {
    // Build splash screen
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(),
      ),
    );

    // Initial pump for animations
    await tester.pump(const Duration(milliseconds: 200));

    // Verify that app name and slogan appear
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appSlogan), findsOneWidget);
    expect(find.text(AppConstants.kelompokNumber), findsOneWidget);

    // Dispose widget so pending timers are cleanly cancelled
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('DaySelectorBar displays full day name Senin instead of Sen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = ScheduleLocalStorage(prefs);
    final repository = ScheduleRepositoryImpl(storage);
    final notificationService = NotificationService();
    final scheduleProvider = ScheduleProvider(repository, notificationService);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<ScheduleProvider>.value(
            value: scheduleProvider,
            child: const DaySelectorBar(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify 'Senin' is displayed fully and 'Sen' is not used
    expect(find.text('Senin'), findsOneWidget);
    expect(find.text('Selasa'), findsOneWidget);
    expect(find.text('Rabu'), findsOneWidget);
    expect(find.text('Sen'), findsNothing);
  });

  testWidgets(
      'ScheduleCard tap Masuk Tepat Waktu awards 5 stars and shows celebration',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = ScheduleLocalStorage(prefs);
    final attendanceProvider = AttendanceProvider(storage);

    const schedule = ScheduleModel(
      id: 'test-sched',
      courseName: 'Pemrograman Web',
      dayOfWeek: 1,
      startTime: '08:00',
      endTime: '10:00',
      room: 'Lab 1',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<AttendanceProvider>.value(
            value: attendanceProvider,
            child: ScheduleCard(
              schedule: schedule,
              onTap: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify the button "Masuk Tepat Waktu (Bintang 5)" exists
    final buttonFinder = find.text('Masuk Tepat Waktu (Bintang 5)');
    expect(buttonFinder, findsOneWidget);

    // Tap check in
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();

    // Verify celebration dialog opened with 5 stars and points
    expect(find.text('Luar Biasa!'), findsOneWidget);
    expect(find.text('+100 POIN KEDISIPLINAN'), findsOneWidget);
    expect(find.text('Rating Bintang 5 Sempurna'), findsOneWidget);

    // Close dialog
    await tester.tap(find.text('Hebat, Terus Disiplin!'));
    await tester.pumpAndSettle();

    // Verify card now shows checked-in 5-star badge
    expect(find.textContaining('Bintang 5 • Tepat Waktu'), findsOneWidget);
  });

  testWidgets(
      'ProfileScreen displays all 3 group members with their photos and NIMs',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = ScheduleLocalStorage(prefs);
    final repository = ScheduleRepositoryImpl(storage);
    final notificationService = NotificationService();
    final scheduleProvider = ScheduleProvider(repository, notificationService);
    final attendanceProvider = AttendanceProvider(storage);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<ScheduleProvider>.value(
              value: scheduleProvider,
            ),
            ChangeNotifierProvider<AttendanceProvider>.value(
              value: attendanceProvider,
            ),
          ],
          child: const ProfileScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify group members section
    expect(find.textContaining('Anggota Kelompok 7'), findsOneWidget);
    expect(find.text('Dela Jumandina M.S'), findsOneWidget);
    expect(find.text('NIM: 20241230008'), findsOneWidget);

    expect(find.text('Sarifatul Maimuna'), findsOneWidget);
    expect(find.text('NIM: 20241230009'), findsOneWidget);

    expect(find.text('Sohibah'), findsOneWidget);
    expect(find.text('NIM: 20241230019'), findsOneWidget);

    // Scroll down to group members section
    final viewPhotoButtons = find.byTooltip('Lihat Foto');
    await tester.ensureVisible(viewPhotoButtons.first);
    await tester.pumpAndSettle();

    expect(viewPhotoButtons, findsNWidgets(3));

    // Tap on the fullscreen button for the first member to view photo dialog
    await tester.tap(viewPhotoButtons.first);
    await tester.pumpAndSettle();

    // Verify dialog opened
    expect(find.text('Tutup'), findsOneWidget);

    // Close dialog
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
  });
}
