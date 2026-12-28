class AppConstants {
  // Nama Koleksi Cloud Firestore
  static const String usersCollection = 'users';
  static const String servicesCollection = 'services';
  static const String goServicesCollection = 'go_services';

  // Daftar 7 Tahap Servis (Sesuai Flowchart)
  static const List<String> tahapanStatus = [
    'Dalam Antrian',
    'Dalam Pengecekan',
    'Konfirmasi Perbaikan',
    'Proses Diperbaiki',
    'Kondisi Selesai',
    'Pembayaran',
    'Siap Diambil / Diantar',
  ];
}