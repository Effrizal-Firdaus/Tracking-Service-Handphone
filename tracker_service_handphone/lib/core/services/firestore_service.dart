import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tracker_service_handphone/core/constants/app_constants.dart';
import 'package:tracker_service_handphone/models/go_service_model.dart';
import 'package:tracker_service_handphone/models/service_ticket_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Generator Kode Unik otomatis (Format: SRV-XXXXXX)
  String generateKodeUnik() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random();
    final code = List.generate(
      6,
      (_) => chars[rnd.nextInt(chars.length)],
    ).join();
    return 'SRV-$code';
  }

  // ================= FITUR TIKET SERVICE (KOLEKSI 'services') =================

  // Admin/Teknisi menerbitkan tiket baru & mengembalikan Kode Unik
  Future<String> buatTiketService({
    required String namaPelanggan,
    required String emailPelanggan,
    required String noHp,
    required String alamat,
    required String modelHp,
    required String keluhanAwal,
    String sumberLayanan = 'konter',
    String? goServiceDocId,
  }) async {
    String kodeUnik;
    do {
      kodeUnik = generateKodeUnik();
    } while ((await _firestore
            .collection(AppConstants.servicesCollection)
            .doc(kodeUnik)
            .get())
        .exists);

    final tiket = ServiceTicketModel(
      kodeUnik: kodeUnik,
      namaPelanggan: namaPelanggan,
      emailPelanggan: emailPelanggan,
      noHp: noHp,
      alamat: alamat,
      modelHp: modelHp,
      keluhanAwal: keluhanAwal,
      statusStep: 1,
      statusLabel: AppConstants.tahapanStatus[0], // 'Dalam Antrian'
      sumberLayanan: sumberLayanan,
    );

    await _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik)
        .set(tiket.toJson());

    // Jika berasal dari Go Service yang dibawa ke konter, tautkan kode uniknya
    if (goServiceDocId != null) {
      await _firestore
          .collection(AppConstants.goServicesCollection)
          .doc(goServiceDocId)
          .update({
            'statusPesanan': 'eskalasi_bengkel',
            'linkedKodeUnik': kodeUnik,
          });
    }

    return kodeUnik;
  }

  Future<void> selesaikanGoServiceDitempat({
    required String docId,
    required int totalBiaya,
    required String metodePembayaran, // 'cash' atau 'qris'
    String catatanPerbaikan = '',
  }) async {
    await FirebaseFirestore.instance
        .collection('go_services')
        .doc(docId)
        .update({
          'status': 'selesai_ditempat',
          'statusPesanan': 'selesai_ditempat',
          'statusLabel': 'Selesai Ditempat (Lunas)',
          'totalBiaya': totalBiaya,
          'metodePembayaran': metodePembayaran,
          'statusPembayaran': 'lunas',
          'catatanPerbaikan': catatanPerbaikan,
          'completedAt': FieldValue.serverTimestamp(),
        });
  }

  // Stream real-time satu tiket berdasarkan Kode Unik (Untuk Pelanggan)
  Stream<ServiceTicketModel?> streamTiketByKode(String kodeUnik) {
    return _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik.trim().toUpperCase())
        .snapshots()
        .map((doc) {
          if (!doc.exists || doc.data() == null) return null;
          return ServiceTicketModel.fromJson(doc.data()!);
        });
  }

  // Stream semua tiket aktif (Untuk Dashboard Operasional Admin & Teknisi)
  Stream<List<ServiceTicketModel>> streamSemuaTiket() {
    return _firestore
        .collection(AppConstants.servicesCollection)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ServiceTicketModel.fromJson(doc.data()))
              .toList(),
        );
  }

  // Teknisi menginput hasil pengecekan (Tahap 2 -> Tahap 3 Konfirmasi Perbaikan)
  Future<void> simpanHasilPengecekan({
    required String kodeUnik,
    required String detailKerusakan,
    required List<String> komponenDiganti,
    required int rincianBiaya,
    required int estimasiHari,
    String? fotoBuktiPengecekan,
  }) async {
    final Map<String, dynamic> data = {
      'detailKerusakan': detailKerusakan,
      'komponenDiganti': komponenDiganti,
      'rincianBiaya': rincianBiaya,
      'estimasiHari': estimasiHari,
      'statusStep': 3,
      'statusLabel': AppConstants.tahapanStatus[2], // 'Konfirmasi Perbaikan'
      'persetujuanPerbaikan': 'pending',
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (fotoBuktiPengecekan != null && fotoBuktiPengecekan.isNotEmpty) {
      data['fotoBuktiPengecekan'] = fotoBuktiPengecekan;
    }

    await _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik)
        .update(data);
  }

  // Pelanggan memilih Setuju / Tidak Setuju pada Tahap 3
  Future<void> responPersetujuanPelanggan(
    String kodeUnik,
    bool isSetuju,
  ) async {
    await _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik)
        .update({
          'persetujuanPerbaikan': isSetuju ? 'setuju' : 'tidak_setuju',
          // Sesuai flowchart: jika Tidak Setuju langsung lompat ke Tahap 7
          'statusStep': isSetuju ? 4 : 7,
          'statusLabel': isSetuju
              ? AppConstants.tahapanStatus[3] // 'Proses Diperbaiki'
              : AppConstants.tahapanStatus[6], // 'Siap Diambil / Diantar'
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  // Teknisi memperbarui tahap pengerjaan (misal Tahap 4 -> 5 -> 6)
  Future<void> updateTahapServis(String kodeUnik, int stepBaru) async {
    await _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik)
        .update({
          'statusStep': stepBaru,
          'statusLabel': AppConstants.tahapanStatus[stepBaru - 1],
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  // Pelanggan klik 'Pembayaran Berhasil' pada Tahap 6
  Future<void> konfirmasiBayarPelanggan(String kodeUnik) async {
    await _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik)
        .update({
          'statusPembayaran': 'menunggu_verifikasi',
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  // Admin memverifikasi pembayaran QRIS (Valid / Tidak Valid)
  Future<void> verifikasiPembayaranAdmin(String kodeUnik, bool isValid) async {
    await _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik)
        .update({
          'statusPembayaran': isValid ? 'lunas' : 'tidak_valid',
          if (isValid) ...{
            'statusStep': 7,
            'statusLabel':
                AppConstants.tahapanStatus[6], // 'Siap Diambil / Diantar'
          },
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  // Pelanggan memilih Diantar / Diambil setelah pembayaran valid -> Lanjut Tahap 7
  Future<void> pilihMetodePengambilan(String kodeUnik, String metode) async {
    await _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik)
        .update({
          'metodePengambilan': metode, // 'diantar' atau 'diambil'
          'statusPengambilan': 'menunggu_admin',
          'pesanAdminPengambilan': '',
          'statusStep': 7,
          'statusLabel':
              AppConstants.tahapanStatus[6], // 'Siap Diambil / Diantar'
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  // Admin mengirim pesan/jadwal wajib (1 arah) ke Customer
  Future<void> kirimPesanAdminPengambilan({
    required String kodeUnik,
    required String pesan,
  }) async {
    await _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik)
        .update({
          'statusPengambilan': 'terkirim',
          'pesanAdminPengambilan': pesan.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  // ================= FITUR GO SERVICE (KOLEKSI 'go_services') =================

  // Pelanggan mengirim formulir Go Service
  Future<void> kirimPesananGoService(GoServiceModel pesanan) async {
    final docRef = _firestore
        .collection(AppConstants.goServicesCollection)
        .doc();
    final data = GoServiceModel(
      id: docRef.id,
      kodeAntrian: pesanan.kodeAntrian,
      namaLengkap: pesanan.namaLengkap,
      email: pesanan.email,
      noHp: pesanan.noHp,
      modelHp: pesanan.modelHp,
      keluhan: pesanan.keluhan,
      alamatLengkap: pesanan.alamatLengkap,
      statusPesanan: 'menunggu',
    );
    await docRef.set(data.toJson());
  }

  // Stream daftar pesanan Go Service untuk Dashboard Operasional
  Stream<List<GoServiceModel>> streamPesananGoService() {
    return FirebaseFirestore.instance
        .collection('go_services')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = Map<String, dynamic>.from(doc.data());
            data['id'] = doc.id;
            final m = GoServiceModel.fromJson(data);
            return GoServiceModel(
              id: m.id,
              kodeAntrian: m.kodeAntrian,
              namaLengkap: m.namaLengkap,
              email: m.email,
              noHp: m.noHp,
              modelHp: m.modelHp,
              keluhan: m.keluhan,
              alamatLengkap: m.alamatLengkap,
              statusPesanan: m.statusPesanan,
              createdAt: m.createdAt,
              totalBiaya: m.totalBiaya,
              metodePembayaran: m.metodePembayaran,
              statusPembayaran: m.statusPembayaran,
              catatanPerbaikan: m.catatanPerbaikan,
              isArchived: data['isArchived'] == true,
            );
          }).toList(),
        );
  }

  // Update status pesanan Go Service (dikonfirmasi / ditolak / selesai_ditempat)
  Future<void> updateStatusGoService(String docId, String statusBaru) async {
    await _firestore
        .collection(AppConstants.goServicesCollection)
        .doc(docId)
        .update({'statusPesanan': statusBaru});
  }

  /// Buat tiket otomatis langsung ke Tahap 6 (Pembayaran) untuk Go Service Selesai di Rumah
  Future<String> buatTiketLangsungPembayaran({
    required String goServiceDocId,
    required String kodeBooking,
    required String namaPelanggan,
    required String emailPelanggan,
    required String noHp,
    required String alamat,
    required String modelHp,
    required String keluhanAwal,
  }) async {
    final kodeUnik = kodeBooking.isNotEmpty
        ? kodeBooking
        : 'GS-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    // 1. Simpan ke koleksi yang sama dengan streamSemuaTiket()
    await _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik)
        .set({
          'kodeUnik': kodeUnik,
          'namaPelanggan': namaPelanggan,
          'emailPelanggan': emailPelanggan,
          'noHp': noHp,
          'alamat': alamat,
          'modelHp': modelHp,
          'keluhanAwal': keluhanAwal,
          'sumberLayanan': 'go_service_ditempat',
          'goServiceDocId': goServiceDocId,
          'statusStep': 6,
          'statusLabel': 'Pembayaran',
          'rincianBiaya': 0,
          'statusPembayaran': 'belum_bayar',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

    // 2. Tandai dokumen di go_services sudah selesai di rumah & masuk pembayaran
    await _firestore
        .collection(AppConstants.goServicesCollection)
        .doc(goServiceDocId)
        .update({
          'status': 'selesai_ditempat',
          'statusPesanan': 'selesai_ditempat',
          'statusLabel': 'Selesai di Rumah (Menunggu Pembayaran)',
          'updatedAt': FieldValue.serverTimestamp(),
        });

    return kodeUnik;
  }

  /// Lunasi pembayaran di Tahap 6 (Cash / QRIS) dan otomatis naik ke Tahap 7
  Future<void> lunasiPembayaranGoServiceDitempat({
    required String kodeUnik,
    String? goServiceDocId,
    required int totalBiaya,
    required String metodePembayaran, // 'cash' atau 'qris'
    String catatanPerbaikan = '',
  }) async {
    final now = FieldValue.serverTimestamp();

    // 1. Update service_tickets -> Tahap 7 (Selesai & Lunas)
    await _firestore
        .collection(AppConstants.servicesCollection)
        .doc(kodeUnik)
        .update({
          'statusStep': 7,
          'statusLabel': 'Selesai & Lunas',
          'rincianBiaya': totalBiaya,
          'metodePembayaran': metodePembayaran,
          'statusPembayaran': 'lunas',
          'detailKerusakan': catatanPerbaikan,
          'updatedAt': now,
          'completedAt': now,
        });

    // 2. Sinkronkan juga status lunas di dokumen go_services (jika ada)
    if (goServiceDocId != null && goServiceDocId.isNotEmpty) {
      await _firestore
          .collection(AppConstants.goServicesCollection)
          .doc(goServiceDocId)
          .update({
            'statusLabel': 'Selesai di Rumah (Lunas)',
            'totalBiaya': totalBiaya,
            'metodePembayaran': metodePembayaran,
            'statusPembayaran': 'lunas',
            'catatanPerbaikan': catatanPerbaikan,
            'completedAt': now,
          });
    }
  }
}
