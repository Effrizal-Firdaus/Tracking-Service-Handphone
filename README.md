=====================================================================================================
# TRACKING SERVICE HANDPHONE 
=====================================================================================================
Dokumentasi repositori kode program aplikasi mobile berbasis **Flutter** untuk manajemen, pelacakan status perbaikan perangkat (*service tracking*), 
serta layanan antar-jemput servis handphone (*Go-Service*). Proyek ini disusun untuk memenuhi tugas mata kuliah **ISB 311 - Sistem Informasi Seluler (Praktikum)**.

=====================================================================================================
## Informasi Mata Kuliah & Anggota Kelompok
=====================================================================================================
- **Mata Kuliah:** ISB 311 - SISTEM INFORMASI SELULER (PRAKTIKUM)
- **Tanggal Pengumpulan:** 06 Januari 2027

_____________________________________________
| No |     Nama Mahasiswa       |    NRP    |
|:--:| :----------------------: | :-------: |
| 1  | Ahmad Raihan Rizqullah   | 162024018 |
| 2  | Effrizal Firdaus         | 162024027 |
| 3  | Ahmad Guntur Ramadhan    | 162024030 |
| 4  | Nauvel Ferdiansyah Mukti | 162024035 |
_____________________________________________

=====================================================================================================
## Alur Kerja & Logika Sistem
=====================================================================================================
Aplikasi memisahkan hak akses dan alur kerja menjadi dua peran utama yang terhubung ke basis data **Firebase Cloud Firestore**:

=====================================================================================================
### 1. Alur Pelanggan (*Customer*)
=====================================================================================================
1. **Akses Informasi (`home`, `panduan_screen`):** Pelanggan melihat halaman utama layanan dan membaca panduan alur penggunaan aplikasi.
2. **Pelacakan Servis (`cek_service`):** Pelanggan memantau progres perbaikan perangkat secara bertahap melalui kartu informasi dan detail tahapan (`tracking_tahapan`, `tracking_detail_screen`, `tracking_kartu_info`).
3. **Konfirmasi Pengecekan & Pembayaran (`hasil_pengecekan_page`, `pembayaran_page`):** Pelanggan memeriksa hasil diagnosa kerusakan dari teknisi dan melanjutkan ke tahap pembayaran.
4. **Bukti Selesai & Ulasan (`bukti_selesai_page`, `review_hasil_servis_page`):** Setelah servis rampung, pelanggan dapat melihat dokumentasi bukti penyelesaian serta mengirimkan ulasan layanan.
5. **Layanan Antar-Jemput (`go_service`):** Pelanggan mengajukan permintaan penjemputan atau pengantaran perangkat handphone.

=====================================================================================================
### 2. Alur Staf & Teknisi (*Operational*)
=====================================================================================================
1. **Autentikasi Staf (`auth`):** Staf masuk ke sistem menggunakan formulir akun (`staff_login_screen`) atau pemindaian kode QR (`qr_login_scanner_screen`).
2. **Dasbor Terpadu (`unified_dashboard`):** Pusat pengelolaan tiket aktif (`tab_tiket`), pesanan layanan *Go-Service* (`tab_go_service`), pembuatan kode tiket/akses (`tab_buat_kode`), dan konfigurasi admin (`pengaturan_dashboard_page`).
3. **Pembaruan Status & Dokumentasi (`tiket`):** Teknisi menginput hasil diagnosa kerusakan (`input_pengecekan_page`), mengambil foto langsung lewat kamera (`kamera_page`), dan mengunggah bukti perangkat selesai diperbaiki (`input_bukti_selesai_page`).
4. **Pengarsipan (`arsip_riwayat_page`):** Seluruh tiket yang telah selesai direkap ke dalam riwayat arsip operasional.

=====================================================================================================
## Teknologi yang Digunakan
=====================================================================================================
* **Framework & Bahasa:** Flutter & Dart
* **Backend & Cloud:** Firebase (`firebase_options.dart`), Cloud Firestore (`firestore_service.dart`), Firebase Authentication (`auth_service.dart`)
* **API & Serialisasi Data:** REST API Email Notification (`email_api.dart`, `email_service.dart`), JSON Serializable (`*.g.dart`), dan sinkronisasi waktu server (`waktu_server.dart`)

=====================================================================================================
## Daftar Lengkap File Kode Program (`lib/`)
=====================================================================================================
Berikut adalah daftar seluruh file kode sumber (70 file Dart) yang menyusun aplikasi di dalam direktori `tracker_service_handphone/lib/`:

=====================================================================================================
### 1. Root & Konfigurasi Utama
=====================================================================================================
- `lib/main.dart` — Titik masuk utama (*entry point*) inisialisasi aplikasi Flutter.
- `lib/firebase_options.dart` — Konfigurasi koneksi proyek ke layanan Firebase.

=====================================================================================================
### 2. Core (`lib/core/`)
=====================================================================================================
- `lib/core/constants/app_constants.dart` — Penyimpanan variabel konstanta global aplikasi.
- `lib/core/services/admin_settings_service.dart` — Logika pengelolaan pengaturan administratif.
- `lib/core/services/auth_service.dart` — Layanan autentikasi dan manajemen sesi pengguna.
- `lib/core/services/email_api.dart` — Definisi *endpoint* API pengiriman email.
- `lib/core/services/email_api.g.dart` — Kode *generated* klien API email.
- `lib/core/services/email_request.dart` — Struktur model permintaan (*request*) payload email.
- `lib/core/services/email_request.g.dart` — Kode *generated* serialisasi JSON permintaan email.
- `lib/core/services/email_service.dart` — Logika pemrosesan dan pengiriman notifikasi email.
- `lib/core/services/firestore_service.dart` — Layanan operasi CRUD database Cloud Firestore.
- `lib/core/services/waktu_server.dart` — Utilitas sinkronisasi cap waktu (*timestamp*) server.

=====================================================================================================
### 3. Models (`lib/models/`)
=====================================================================================================
- `lib/models/go_service_model.dart` — Model struktur data pesanan layanan *Go-Service*.
- `lib/models/go_service_model.g.dart` — Kode *generated* serialisasi JSON `GoServiceModel`.
- `lib/models/service_ticket_model.dart` — Model struktur data tiket servis handphone.
- `lib/models/service_ticket_model.g.dart` — Kode *generated* serialisasi JSON `ServiceTicketModel`.
- `lib/models/user_model.dart` — Model struktur data profil dan peran pengguna.
- `lib/models/user_model.g.dart` — Kode *generated* serialisasi JSON `UserModel`.

=====================================================================================================
### 4. Screens — Splash & Autentikasi (`lib/screens/splash/` & `lib/screens/auth/`)
=====================================================================================================
- `lib/screens/splash/splash_screen.dart` — Tampilan layar pembuka saat aplikasi dimuat.
- `lib/screens/auth/staff_login_screen.dart` — Halaman masuk (*login*) untuk staf dan teknisi.
- `lib/screens/auth/qr_login_scanner_screen.dart` — Halaman pemindai kode QR untuk autentikasi cepat.
- `lib/screens/auth/widgets/staff_login_widgets.dart` — Komponen UI pendukung halaman login staf.
- `lib/screens/auth/widgets/qr_login_widgets.dart` — Komponen UI pendukung pemindai QR.

=====================================================================================================
### 5. Screens — Pelanggan (`lib/screens/customer/`)
=====================================================================================================
- `lib/screens/customer/customer_main_screen.dart` — Kerangka navigasi utama sisi pelanggan.
- `lib/screens/customer/home/home_tab.dart` — Halaman tab beranda pelanggan.
- `lib/screens/customer/home/home_widgets.dart` — Komponen UI pendukung halaman beranda.
- `lib/screens/customer/go_service/go_service_tab.dart` — Halaman tab pemesanan layanan antar-jemput (*Go-Service*).
- `lib/screens/customer/go_service/go_service_widgets.dart` — Komponen UI pendukung fitur *Go-Service*.
- `lib/screens/customer/cek_service/cek_service_tab.dart` — Halaman tab pencarian dan pemantauan status servis.
- `lib/screens/customer/cek_service/cek_service_widgets.dart` — Komponen UI pendukung halaman cek servis.
- `lib/screens/customer/cek_service/panduan_screen.dart` — Halaman panduan tata cara penggunaan layanan servis.
- `lib/screens/customer/cek_service/tracking_detail_screen.dart` — Layar rincian informasi pelacakan perangkat.
- `lib/screens/customer/cek_service/tracking_kartu_info.dart` — Komponen kartu ringkasan status perangkat.
- `lib/screens/customer/cek_service/tracking_tahapan.dart` — Komponen visualisasi progres tahapan pengerjaan servis.
- `lib/screens/customer/cek_service/hasil_pengecekan_page.dart` — Halaman rincian hasil diagnosa dan estimasi biaya.
- `lib/screens/customer/cek_service/pembayaran_page.dart` — Halaman proses pembayaran biaya servis.
- `lib/screens/customer/cek_service/bukti_selesai_page.dart` — Halaman tampilan bukti foto perangkat selesai diservis.
- `lib/screens/customer/cek_service/review_hasil_servis_page.dart` — Halaman input ulasan dan penilaian layanan oleh pelanggan.

=====================================================================================================
### 6. Screens — Operasional & Teknisi (`lib/screens/operational/`)
=====================================================================================================
- `lib/screens/operational/dashboard/unified_dashboard.dart` — Halaman dasbor utama terpadu untuk staf/teknisi.
- `lib/screens/operational/dashboard/menu_dashboard.dart` — Menu navigasi pada dasbor operasional.
- `lib/screens/operational/dashboard/dashboard_widgets.dart` — Komponen UI pendukung dasbor operasional.
- `lib/screens/operational/dashboard/tab_tiket.dart` — Tab pengelolaan daftar tiket servis masuk dan aktif.
- `lib/screens/operational/dashboard/tab_go_service.dart` — Tab pengelolaan pesanan layanan *Go-Service*.
- `lib/screens/operational/dashboard/tab_buat_kode.dart` — Tab pembuatan kode tiket/akses baru.
- `lib/screens/operational/dashboard/pengaturan_dashboard_page.dart` — Halaman pengaturan sistem dan operasional admin.
- `lib/screens/operational/tiket/detail_tiket_page.dart` — Halaman rincian lengkap tiket servis untuk teknisi.
- `lib/screens/operational/tiket/panel_tiket.dart` — Panel kontrol aksi pembaruan status tiket.
- `lib/screens/operational/tiket/input_pengecekan_page.dart` — Formulir input hasil diagnosa pengecekan kerusakan.
- `lib/screens/operational/tiket/input_bukti_selesai_page.dart` — Formulir unggah dokumentasi bukti servis selesai.
- `lib/screens/operational/tiket/kamera_page.dart` — Antarmuka kamera langsung untuk pengambilan foto dokumentasi.
- `lib/screens/operational/riwayat/arsip_riwayat_page.dart` — Halaman arsip dan riwayat tiket servis yang telah selesai.

=====================================================================================================
### 7. Widgets Global (`lib/widgets/`)
=====================================================================================================
- `lib/widgets/animasi_halus.dart` — Komponen efek animasi antar-elemen UI.
- `lib/widgets/cek_koneksi.dart` — Widget deteksi dan indikator status koneksi internet.
- `lib/widgets/format_rupiah.dart` — Utilitas pemformatan angka ke mata uang Rupiah (IDR).
- `lib/widgets/foto.dart` — Komponen penampil dan pemuat gambar/foto.
- `lib/widgets/konfirmasi.dart` — Dialog *pop-up* konfirmasi tindakan pengguna.
- `lib/widgets/lipat_keyboard.dart` — Utilitas penutup *keyboard* otomatis saat area luar disentuh.
- `lib/widgets/notch_dock_nav_bar.dart` — Komponen bilah navigasi bawah (*bottom navigation bar*) kustom.
- `lib/widgets/proses.dart` — Indikator *loading* saat proses asinkron berjalan.
- `lib/widgets/ruang_keyboard.dart` — Penyesuai tata letak ruang saat *keyboard* muncul.
- `lib/widgets/tombol_salin.dart` — Tombol cepat untuk menyalin teks/kode tiket ke *clipboard*.
- `lib/widgets/top_toast.dart` — Notifikasi pesan singkat (*toast*) di bagian atas layar.
- `lib/widgets/transisi_halus.dart` — Efek transisi perpindahan antar-halaman.
- `lib/widgets/warna_peran.dart` — Pengaturan skema warna berdasarkan peran pengguna.
