import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/app_theme.dart';
import 'data/datasources/schedule_local_storage.dart';
import 'data/repositories/schedule_repository.dart';
import 'domain/services/notification_service.dart';
import 'presentation/providers/attendance_provider.dart';
import 'presentation/providers/schedule_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Kunci orientasi ke Portrait untuk pengalaman mobile yang optimal
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Inisialisasi format tanggal bahasa Indonesia
  await initializeDateFormatting('id_ID', null);

  // Inisialisasi SharedPreferences dan Storage
  final sharedPreferences = await SharedPreferences.getInstance();
  final localStorage = ScheduleLocalStorage(sharedPreferences);
  await localStorage.initFirstRunSeed();

  // Inisialisasi Repository dan Service Notifikasi
  final scheduleRepository = ScheduleRepositoryImpl(localStorage);
  final notificationService = NotificationService();
  await notificationService.initialize();

  // Jalankan Aplikasi dengan Provider
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) =>
              SettingsProvider(scheduleRepository, notificationService),
        ),
        ChangeNotifierProvider<ScheduleProvider>(
          create: (_) =>
              ScheduleProvider(scheduleRepository, notificationService),
        ),
        ChangeNotifierProvider<AttendanceProvider>(
          create: (_) => AttendanceProvider(localStorage),
        ),
      ],
      child: const JadwalKuApp(),
    ),
  );
}

class JadwalKuApp extends StatelessWidget {
  const JadwalKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}
