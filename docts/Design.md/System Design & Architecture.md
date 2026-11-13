# Dokumen Desain Sistem & Arsitektur (Technical Design Document) - Jadwalku

Dokumen ini menjelaskan arsitektur, model data, struktur komponen UI, serta strategi pengelolaan status (state management) untuk aplikasi mobile Flutter **Jadwalku**, berdasarkan spesifikasi pada PRD.

---

## 1. Tinjauan Arsitektur (Architecture Overview)

Aplikasi ini menggunakan pola **Clean Architecture** yang dipadukan dengan **Layered Architecture** untuk memisahkan tanggung jawab modul, mempermudah pemeliharaan, serta mendukung pengujian perangkat lunak.

```
       +------------------------------------+
       |            UI / Screen             |
       +------------------------------------+
                         |
                         v
       +------------------------------------+
       |       State Management (BLoC/      |
       |       Provider/Riverpod)           |
       +------------------------------------+
                         |
                         v
       +------------------------------------+
       |        Repository Layer            |
       +------------------------------------+
            /                          \
           v                            v
+-----------------------+    +-----------------------+
| Local Database (Hive/ |    | Local Notification    |
|       SQLite)         |    |    Service (Plugin)   |
+-----------------------+    +-----------------------+
```

### Layer Utama:

1. **Presentation Layer (Tampilan):** Terdiri dari Widget Flutter, Layar UI, Komponen, dan Pengelola Status (State Controller).
2. **Domain/Business Logic Layer:** Model data aplikasi, alur kerja (use cases), dan logika aturan pengingat (notifikasi).
3. **Data Layer:** Implementasi penyimpanan lokal (Hive atau SQLite) dan pemanggilan layanan native perangkat (*Flutter Local Notifications*).

---

## 2. Model Data & Skema Basis Data

### 2.1 Model Jadwal Kuliah (`Schedule`)

| Nama Field | Tipe Data | Batasan (Constraint) | Deskripsi |
| :--- | :--- | :--- | :--- |
| `id` | String / int | Primary Key, Auto-gen | Identitas unik untuk setiap entri jadwal |
| `courseName` | String | Non-null | Nama mata kuliah |
| `dayOfWeek` | int | 1 (Senin) s.d. 7 (Minggu) | Hari pelaksanaan kuliah |
| `startTime` | TimeOfDay / String | Format HH:mm | Waktu mulai kuliah |
| `endTime` | TimeOfDay / String | Format HH:mm | Waktu selesai kuliah |
| `lecturer` | String | Nullable | Nama dosen pengampu |
| `room` | String | Non-null | Kode ruangan / lokasi kelas |
| `isNotificationEnabled` | bool | Default: `true` | Sakelar pengingat individu untuk jadwal terkait |

### 2.2 Model Pengaturan Notifikasi (`NotificationSettings`)

| Nama Field | Tipe Data | Default | Deskripsi |
| :--- | :--- | :--- | :--- |
| `isEnabled` | bool | `true` | Sakelar utama untuk mengaktifkan/nonaktifkan notifikasi |
| `reminderOffset` | int | `10` | Jarak waktu pengingat sebelum kelas (5, 10, atau 15 menit) |

---

## 3. Hirarki Layar & Pemetaan Tampilan (Screen Mapping)

```
App Root
├── Halaman Utama / Dashboard
│   ├── Bar Pemilih Hari (Tab Senin - Minggu)
│   ├── Daftar Kartu Jadwal
│   │   └── Item Kartu Jadwal (Aksi: Edit, Hapus, Detail)
│   └── Tombol Tambah (Floating Action Button)
├── Formulir Tambah / Edit Jadwal
│   ├── Input Nama Mata Kuliah
│   ├── Pilihan Hari (Dropdown/Picker)
│   ├── Pilihan Waktu Mulai & Selesai
│   ├── Input Nama Dosen
│   ├── Input Ruangan
│   └── Tombol Simpan / Perbarui
└── Layar Pengaturan Notifikasi
    ├── Sakelar Notifikasi Utama (On/Off)
    └── Pilihan Waktu Pengingat (5 menit, 10 menit, 15 menit)
```

---

## 4. Spesifikasi UI/UX

### 4.1 Panduan Warna (Color Palette)

* **Warna Utama (Primary):** *Deep Blue* (`#1E3A8A`) — Memberikan kesan rapi, profesional, dan fokus akademis.
* **Warna Sekunder (Accent):** *Amber / Coral* (`#F59E0B`) — Digunakan untuk badge notifikasi, status aktif, dan tombol aksi utama (CTA).
* **Latar Belakang (Background):** *Soft Light Gray* (`#F9FAFB`) — Menjaga kenyamanan mata saat membaca informasi.
* **Permukaan (Surface/Cards):** *Pure White* (`#FFFFFF`) dengan efek bayangan halus.
* **Teks Utama:** *Dark Slate* (`#1F2937`).
* **Teks Sekunder:** *Cool Gray* (`#6B7280`).

### 4.2 Tipografi

* **Font Family:** Inter atau Poppins (Sans-serif yang bersih dan modern).
* **Judul / Heading:** Semi-bold hingga Bold (18sp - 24sp).
* **Teks Utama / Kartu:** Regular hingga Medium (14sp - 16sp).
* **Keterangan / Badge:** Regular (12sp).

---

## 5. Implementasi Teknis & Dependensi

### 5.1 Dependensi Flutter (Packages)

* `flutter_local_notifications`: Mengelola penjadwalan dan pemanggilan notifikasi lokal di Android/iOS.
* `timezone`: Memastikan notifikasi dijadwalkan secara presisi berdasarkan zona waktu lokal.
* `hive` / `hive_flutter` (atau `sqflite`): Basis data lokal yang cepat dan ringan agar data jadwal tersimpan permanen secara offline.
* `provider` / `flutter_bloc`: Pengelolaan status (*state management*) agar perubahan data langsung diperbarui di tampilan UI.
* `intl`: Untuk format tanggal dan waktu lokal Indonesia.

### 5.2 Logika & Alur Kerja Notifikasi

1. **Penjadwalan Notifikasi:**
   * Saat jadwal baru ditambahkan atau diubah:
     1. Hitung waktu Notifikasi = `startTime - notificationSettings.reminderOffset`.
     2. Panggil fungsi `FlutterLocalNotificationsPlugin.zonedSchedule()` secara berkala setiap minggu sesuai `dayOfWeek`.

2. **Perubahan / Penghapusan Data:**
   * Jika jadwal diubah atau dihapus, panggil fungsi `cancel(schedule.id)` untuk membatalkan pengingat yang lama sebelum membuat pengingat baru.

3. **Pengaturan Global:**
   * Jika sakelar notifikasi utama dimatikan (*OFF*), jalankan `cancelAll()`. Ketika diaktifkan kembali (*ON*), buat ulang seluruh penjadwalan notifikasi.

---

## 6. Pengujian & Verifikasi Kualitas (Testing Strategy)

1. **Uji Coba CRUD Data:**
   * Memastikan jadwal yang ditambah/diedit tetap tersimpan meski aplikasi ditutup total dan dibuka kembali (*persistence check*).
   * Memastikan jadwal yang dihapus hilang dari daftar dan pengingatnya terhapus secara otomatis.

2. **Uji Coba Notifikasi:**
   * Membuat jadwal percobaan beberapa menit ke depan dengan pengingat 5 menit untuk memastikan pesan notifikasi muncul tepat waktu di *notification tray* ponsel.

3. **Uji Coba Penggunaan Offline:**
   * Menguji seluruh fungsi pembuatan dan penyuntingan jadwal tanpa koneksi internet.