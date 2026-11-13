class AppConstants {
  static const String appName = 'JadwalKu';
  static const String appSlogan = 'Kelola Jadwal Kuliahmu dengan Mudah';
  static const String appVersion = '1.0.0';

  // Anggota Kelompok 7
  static const String kelompokNumber = 'Kelompok 7';
  static const List<Map<String, String>> groupMembers = [
    {
      'name': 'Dela Jumandina M.S',
      'nim': '20241230008',
      'image': 'assets/images/members/dela.png',
    },
    {
      'name': 'Sarifatul Maimuna',
      'nim': '20241230009',
      'image': 'assets/images/members/sarifatul.png',
    },
    {
      'name': 'Sohibah',
      'nim': '20241230019',
      'image': 'assets/images/members/sohibah.png',
    },
  ];

  // Pemetaan Hari (1 = Senin s.d. 7 = Minggu)
  static const Map<int, String> dayNames = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
    7: 'Minggu',
  };

  static const Map<int, String> dayShortNames = {
    1: 'Sen',
    2: 'Sel',
    3: 'Rab',
    4: 'Kam',
    5: 'Jum',
    6: 'Sab',
    7: 'Min',
  };

  // Opsi Pengingat Notifikasi (menit)
  static const List<int> reminderOffsetOptions = [5, 10, 15];

  // Storage Keys
  static const String prefsScheduleKey = 'jadwalku_schedules_key';
  static const String prefsSettingsKey = 'jadwalku_notification_settings_key';
  static const String prefsAttendanceKey = 'jadwalku_attendance_records_key';
  static const String prefsFirstRunKey = 'jadwalku_first_run_v1';

  // Gamifikasi & Poin Masuk Tepat Waktu
  static const int onTimePoints = 100;
  static const int onTimeStars = 5;
}
