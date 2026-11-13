# Product Requirements Document (PRD)
## Aplikasi Mobile JadwalKu

## 1. Informasi Umum

- **Nama aplikasi:** JadwalKu
- **Jenis produk:** Aplikasi mobile untuk mengelola jadwal kuliah
- **Tema:** JadwalKu
- **Framework:** Flutter (pada file sumber tertulis "flatter")
- **Kelompok:** 7

### Anggota Kelompok
1. Dela Jumandina M.S (20241230008)
2. Sarifatul Maimuna (20241230009)
3. Sohibah (20241230019)

## 2. Latar Belakang

Mahasiswa perlu mengatur jadwal perkuliahan berdasarkan hari, jam, dan mata kuliah. Jika informasi jadwal tidak tersusun rapi, mahasiswa dapat lupa jadwal kuliah atau ruang kelas. Jadwal yang dicatat di buku atau kertas juga dapat membutuhkan waktu lebih lama untuk dicari.

Aplikasi JadwalKu dirancang untuk membantu mahasiswa melihat dan mengelola jadwal perkuliahan dalam satu aplikasi, termasuk memperbarui informasi jika ada perubahan jam atau ruangan.

## 3. Tujuan dan Manfaat

Tujuan dan manfaat aplikasi JadwalKu adalah:

1. Memudahkan mahasiswa melihat jadwal kuliah berdasarkan hari, jam, dan mata kuliah.
2. Mengurangi risiko lupa jadwal kuliah karena informasi perkuliahan tersusun rapi.
3. Memudahkan pengaturan jadwal jika ada perubahan jam atau ruangan.
4. Menghemat waktu karena mahasiswa tidak perlu mencari jadwal di catatan atau kertas.
5. Membantu mahasiswa lebih teratur dalam menjalani kegiatan perkuliahan.

## 4. Target Pengguna

Target pengguna yang tersirat dalam rancangan adalah mahasiswa yang perlu melihat dan mengelola jadwal perkuliahan. File sumber tidak menjelaskan kelompok pengguna lain secara khusus.

## 5. Fitur Aplikasi

### 5.1. Halaman Utama
Menampilkan jadwal kuliah berdasarkan hari, lengkap dengan jam dan nama mata kuliah.

### 5.2. Tambah Jadwal Kuliah
Pengguna dapat memasukkan:
- Nama mata kuliah
- Hari kuliah
- Jam kuliah
- Nama dosen
- Ruangan

### 5.3. Notifikasi Pengingat Kuliah
Aplikasi memberikan notifikasi sebelum kelas dimulai, misalnya 5, 10, atau 15 menit sebelumnya.

### 5.4. Pengaturan Notifikasi
Pengguna dapat mengaktifkan atau menonaktifkan pengingat serta memilih berapa menit sebelum kuliah notifikasi muncul.

### 5.5. Edit Jadwal
Pengguna dapat mengubah informasi jadwal apabila ada perubahan jam atau ruangan.

### 5.6. Hapus Jadwal
Pengguna dapat menghapus mata kuliah yang tidak diperlukan dari daftar.

### 5.7. Pilih Hari
Pengguna dapat melihat jadwal untuk hari tertentu, seperti Senin, Selasa, dan seterusnya.

### 5.8. Simpan Jadwal
Jadwal yang sudah ditambahkan tetap tersimpan meskipun aplikasi ditutup.

## 6. Alur Penggunaan Utama

Berdasarkan fitur yang tercantum dalam file sumber, alur utama aplikasi adalah:

1. Pengguna membuka aplikasi dan melihat halaman utama.
2. Pengguna memilih hari untuk melihat jadwal kuliah.
3. Pengguna menambahkan jadwal dengan mengisi nama mata kuliah, hari, jam, nama dosen, dan ruangan.
4. Pengguna menyimpan jadwal yang telah ditambahkan.
5. Pengguna dapat mengedit atau menghapus jadwal jika diperlukan.
6. Pengguna mengatur notifikasi pengingat sebelum kelas dimulai.

## 7. Kebutuhan Fungsional

| ID | Kebutuhan | Deskripsi |
|---|---|---|
| FR-01 | Menampilkan jadwal | Sistem menampilkan jadwal kuliah berdasarkan hari, jam, dan mata kuliah. |
| FR-02 | Menambah jadwal | Pengguna dapat memasukkan informasi mata kuliah, hari, jam, dosen, dan ruangan. |
| FR-03 | Notifikasi pengingat | Sistem memberi pengingat sebelum kelas dimulai, sesuai pilihan waktu yang tersedia. |
| FR-04 | Pengaturan notifikasi | Pengguna dapat mengaktifkan atau menonaktifkan notifikasi dan memilih waktu pengingat. |
| FR-05 | Mengedit jadwal | Pengguna dapat mengubah informasi jadwal, khususnya jam atau ruangan. |
| FR-06 | Menghapus jadwal | Pengguna dapat menghapus mata kuliah dari daftar. |
| FR-07 | Memilih hari | Pengguna dapat menampilkan jadwal berdasarkan hari yang dipilih. |
| FR-08 | Menyimpan jadwal | Data jadwal tetap tersedia setelah aplikasi ditutup. |

## 8. Tahapan Perancangan UI/UX

### 8.1. User Research (Riset Pengguna)
Menentukan kebutuhan pengguna, misalnya mahasiswa yang sering lupa jadwal kuliah atau ruang kelas.

### 8.2. Menentukan Fitur dan Alur
Menentukan fitur yang dibutuhkan, seperti melihat, menambah, mengedit, dan menghapus jadwal.

### 8.3. UI Design (Desain Tampilan)
Membuat tampilan aplikasi menggunakan Figma, termasuk warna, tombol, ikon, tulisan, dan susunan jadwal.

### 8.4. UX Prototype (Prototipe)
Menghubungkan desain antarlayar agar dapat dicoba. Contohnya, tombol tambah jadwal mengarah ke formulir jadwal baru.

### 8.5. Usability Testing (Pengujian Kegunaan)
Meminta teman mencoba desain untuk memastikan tampilan mudah dipahami dan digunakan.

## 9. Kebutuhan Nonfungsional

File sumber tidak mencantumkan kebutuhan nonfungsional secara terperinci. Sebagai kebutuhan awal yang dapat dipertimbangkan saat pengembangan, aplikasi sebaiknya:
- Memiliki tampilan yang mudah dipahami.
- Menyajikan informasi jadwal dengan rapi dan mudah dibaca.
- Menyimpan jadwal agar tetap tersedia setelah aplikasi ditutup.
- Menjalankan pengingat sesuai pengaturan pengguna, dengan memperhatikan izin notifikasi perangkat.

Poin pada bagian ini merupakan usulan pelengkap, bukan rincian yang tertulis langsung dalam file sumber.

## 10. Kriteria Keberhasilan

Sebagai usulan untuk menguji hasil pengembangan, aplikasi dapat dianggap memenuhi kebutuhan awal apabila pengguna dapat:
1. Melihat jadwal berdasarkan hari.
2. Menambah jadwal dengan informasi yang diperlukan.
3. Mengubah dan menghapus jadwal.
4. Mengatur pengingat 5, 10, atau 15 menit sebelum kelas.
5. Menutup dan membuka kembali aplikasi tanpa kehilangan jadwal yang tersimpan.

Kriteria ini disusun dari fitur yang disebutkan dalam file sumber.

## 11. Batasan Ruang Lingkup

Berdasarkan rancangan awal, ruang lingkup aplikasi berfokus pada pengelolaan jadwal kuliah, yaitu menampilkan, menambah, mengedit, menghapus, memilih hari, menyimpan jadwal, dan mengatur notifikasi. File sumber tidak menyebutkan fitur seperti sinkronisasi kalender eksternal, akun pengguna, penyimpanan cloud, atau berbagi jadwal.

## 12. Kesimpulan

JadwalKu merupakan rancangan aplikasi mobile untuk membantu mahasiswa mengelola jadwal perkuliahan secara lebih teratur. Fitur utamanya meliputi tampilan jadwal berdasarkan hari, penambahan dan pengubahan jadwal, penghapusan jadwal, penyimpanan data, serta notifikasi pengingat sebelum kelas dimulai.

Proses perancangan UI/UX dilakukan melalui riset pengguna, penentuan fitur dan alur, desain tampilan, pembuatan prototipe, dan pengujian kegunaan. Aplikasi ini diharapkan memudahkan mahasiswa melihat informasi perkuliahan dan mengurangi risiko lupa jadwal.
