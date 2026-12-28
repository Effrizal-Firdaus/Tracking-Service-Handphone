part of '../dashboard/unified_dashboard.dart';

class DetailTiketPage extends StatelessWidget {
  final ServiceTicketModel tiket;
  final FirestoreService firestoreService;
  final VoidCallback onKirimEmail;
  final VoidCallback onInputPengecekan;

  const DetailTiketPage({
    super.key,
    required this.tiket,
    required this.firestoreService,
    required this.onKirimEmail,
    required this.onInputPengecekan,
  });

  static const Map<int, String> stepLabels = {
    1: 'Dalam Antrian',
    2: 'Dalam Pengecekan',
    3: 'Konfirmasi Perbaikan',
    4: 'Proses Diperbaiki',
    5: 'Kondisi Selesai',
    6: 'Pembayaran',
    7: 'Siap Diambil/Diantar',
  };

  @override
  Widget build(BuildContext context) {
    final step = tiket.statusStep;
    final label = stepLabels[step] ?? 'Tahap $step';

    return Scaffold(
      resizeToAvoidBottomInset: false, // latar & footer tetap diam
      backgroundColor: warnaPeran(const Color(0xFFEFF6FF)),
      body: Stack(
        children: [
          // 1. MOTIF GELOMBANG BIRU ATAS
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 240,
            child: CustomPaint(
              painter: _TopWavePainter(),
              child: const SizedBox.expand(),
            ),
          ),

          // Aksen ikon dokumen centang di kanan atas
          Positioned(
            right: 22,
            top: 56,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                boxShadow: [
                  BoxShadow(
                    color: warnaPeran(const Color(0xFF0047AB)).withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.fact_check_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),

          // 2. MOTIF GELOMBANG BIRU PALING BAWAH
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 110,
            child: CustomPaint(
              painter: _BottomWavePainter(),
              child: const SizedBox.expand(),
            ),
          ),

          // 3. KONTEN UTAMA + FOOTER MENEMPEL DI PALING BAWAH
          SafeArea(
            child: LipatKeyboard(
              jarak: 400,
              builder: (_, kendali) => Column(
                children: [
                  // App Bar Kustom
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onVerticalDragUpdate: kendali.geser,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.22),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.10),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        tiket.kodeUnik,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                    TombolSalin(tiket.kodeUnik, warna: Colors.white),
                                  ],
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.90),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 42),
                        ],
                      ),
                    ),
                  ),
  
                  // Area Tengah (Scrollable)
                  Expanded(
                    child: RuangKeyboard(
                      tertutup: 40, // tinggi footer
                      child: SingleChildScrollView(
                        physics: kendali.fisika,
                        padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                        child: Column(
                          children: [
                            Lipat(
                              lipat: kendali.lipat,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // KARTU PUTIH UTAMA
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(28),
                                      boxShadow: [
                                        BoxShadow(
                                          color: warnaPeran(const Color(0xFF0A4DA2))
                                              .withValues(alpha: 0.12),
                                          blurRadius: 26,
                                          offset: const Offset(0, 12),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        // Header Kartu: Ilustrasi HP + Kode Tracking
                                        Row(
                                          children: [
                                            SizedBox(
                                              width: 84,
                                              height: 84,
                                              child: Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  Container(
                                                    width: 78,
                                                    height: 78,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      gradient: LinearGradient(
                                                        begin: Alignment.topLeft,
                                                        end: Alignment.bottomRight,
                                                        colors: [
                                                          warnaPeran(const Color(0xFFE0F2FE)),
                                                          warnaPeran(const Color(0xFF93C5FD)),
                                                        ],
                                                      ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: warnaPeran(const Color(0xFF3B82F6))
                                                              .withValues(alpha: 0.25),
                                                          blurRadius: 12,
                                                          offset: const Offset(0, 5),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Icon(
                                                    Icons.smartphone_rounded,
                                                    size: 50,
                                                    color: warnaPeran(const Color(0xFF0A3D91)),
                                                  ),
                                                  Positioned(
                                                    right: 4,
                                                    bottom: 8,
                                                    child: Container(
                                                      padding: const EdgeInsets.all(4.5),
                                                      decoration: BoxDecoration(
                                                        gradient: LinearGradient(
                                                          colors: [
                                                            warnaPeran(const Color(0xFF005BEA)),
                                                            warnaPeran(const Color(0xFF00A8FF)),
                                                          ],
                                                        ),
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          color: Colors.white,
                                                          width: 2.5,
                                                        ),
                                                      ),
                                                      child: const Icon(
                                                        Icons.check_rounded,
                                                        size: 14,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: warnaPeran(const Color(0xFFE3F2FD)),
                                                      borderRadius: BorderRadius.circular(
                                                        12,
                                                      ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons.qr_code_2_rounded,
                                                          size: 14,
                                                          color: warnaPeran(const Color(0xFF0A4DA2)),
                                                        ),
                                                        SizedBox(width: 5),
                                                        Text(
                                                          'Kode Tracking Servis',
                                                          style: TextStyle(
                                                            fontSize: 12.5,
                                                            fontWeight: FontWeight.w700,
                                                            color: warnaPeran(const Color(0xFF0A4DA2)),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  SelectableText(
                                                    tiket.kodeUnik,
                                                    style: TextStyle(
                                                      fontSize: 21,
                                                      fontWeight: FontWeight.w900,
                                                      color: warnaPeran(const Color(0xFF0A2540)),
                                                      letterSpacing: 0.6,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
    
                                        const SizedBox(height: 18),
                                        Divider(
                                          height: 1,
                                          color: warnaPeran(const Color(0xFFEAF1FB)),
                                        ),
                                        const SizedBox(height: 12),
    
                                        // 4 Baris Info Pelanggan
                                        _modernInfoRow(
                                          icon: Icons.person_rounded,
                                          label: 'Nama Pelanggan',
                                          value: tiket.namaPelanggan,
                                        ),
                                        _dividerThin(),
                                        _modernInfoRow(
                                          icon: Icons.smartphone_rounded,
                                          label: 'Model HP',
                                          value: tiket.modelHp,
                                        ),
                                        _dividerThin(),
                                        _modernInfoRow(
                                          icon: Icons.error_rounded,
                                          label: 'Keluhan',
                                          value: tiket.keluhanAwal.isEmpty
                                              ? '-'
                                              : tiket.keluhanAwal,
                                        ),
                                        _dividerThin(),
                                        _modernInfoRow(
                                          icon: Icons.email_rounded,
                                          label: 'Email',
                                          value: tiket.emailPelanggan.isEmpty
                                              ? '-'
                                              : tiket.emailPelanggan,
                                        ),
                                      ],
                                    ),
                                  ),
    
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                            // TOMBOL UTAMA SESUAI TAHAP
                            if (step == 1)
                              _gradientPillButton(
                                label: 'Konfirmasi',
                                icon: Icons.check_circle_rounded,
                                onTap: () async {
                                  try {
                                    await denganProses(
                                      context,
                                      () => firestoreService
                                          .updateTahapServis(tiket.kodeUnik, 2)
                                          .timeout(const Duration(seconds: 10)),
                                      pesan: 'Menyimpan...',
                                    );
                                    if (context.mounted) Navigator.pop(context);
                                  } catch (e) {
                                    if (context.mounted) {
                                      TopToast.gagal(context, 'Belum tersimpan ke server, cek koneksi. ($e)');
                                    }
                                  }
                                },
                              ),
                            if (step == 2)
                              _gradientPillButton(
                                label: 'Input Pengecekan',
                                icon: Icons.edit_note_rounded,
                                onTap: () async {
                                  final sukses = await Navigator.push<bool>(
                                    context,
                                    RuteSamping(
                                      builder: (_) => InputPengecekanPage(
                                        tiket: tiket,
                                        firestoreService: firestoreService,
                                      ),
                                    ),
                                  );
                                  // Kalau sudah berhasil dikirim ke pelanggan, baru kembali ke list
                                  if (sukses == true && context.mounted) {
                                    Navigator.pop(context);
                                  }
                                },
                              ),
                            if (step == 4)
                              _gradientPillButton(
                                label: 'Tandai Kondisi Selesai',
                                icon: Icons.task_alt_rounded,
                                onTap: () async {
                                  await denganProses(
                                    context,
                                    () => firestoreService.updateTahapServis(
                                      tiket.kodeUnik,
                                      5,
                                    ),
                                    pesan: 'Menyimpan...',
                                    tampilGagal: true,
                                  );
                                  if (context.mounted) Navigator.pop(context);
                                },
                              ),
                            if (step == 5)
                              _gradientPillButton(
                                label: 'Upload Bukti Selesai & Bayar',
                                icon: Icons.verified_rounded,
                                onTap: () async {
                                  final sukses = await Navigator.push<bool>(
                                    context,
                                    RuteSamping(
                                      builder: (_) =>
                                          InputBuktiSelesaiPage(tiket: tiket),
                                    ),
                                  );
                                  if (sukses == true && context.mounted) {
                                    Navigator.pop(context);
                                  }
                                },
                              ),
                            if (step == 6 &&
                                tiket.sumberLayanan == 'go_service_ditempat' &&
                                tiket.statusPembayaran != 'lunas')
                              _PanelPembayaranDitempat(
                                tiket: tiket,
                                firestoreService: firestoreService,
                                onSelesai: () {
                                  if (context.mounted) Navigator.pop(context);
                                },
                              ),
                            if (step == 6 &&
                                tiket.statusPembayaran == 'menunggu_verifikasi')
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () async {
                                        await denganProses(
                                          context,
                                          () => firestoreService
                                              .verifikasiPembayaranAdmin(
                                                tiket.kodeUnik,
                                                false,
                                              ),
                                          pesan: 'Menyimpan...',
                                          tampilGagal: true,
                                        );
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                        }
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFFDC2626),
                                        side: const BorderSide(
                                          color: Color(0xFFDC2626),
                                          width: 1.5,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 15,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(30),
                                        ),
                                      ),
                                      child: const Text(
                                        'Tolak (Ulang)',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _gradientPillButton(
                                      label: 'Valid (Lunas)',
                                      icon: Icons.verified_rounded,
                                      onTap: () async {
                                        await denganProses(
                                          context,
                                          () => firestoreService
                                              .verifikasiPembayaranAdmin(
                                                tiket.kodeUnik,
                                                true,
                                              ),
                                          pesan: 'Menyimpan...',
                                          tampilGagal: true,
                                        );
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            if (tiket.statusPembayaran == 'bayar_di_akhir') ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFBEB),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFFCD34D),
                                    width: 1.4,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.payments_rounded,
                                          color: Color(0xFFD97706),
                                          size: 22,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Pembayaran Cash (Tunai)',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF92400E),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Customer memilih bayar tunai saat serah terima perangkat. Tandai lunas jika uang sudah diterima.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF78350F),
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: FilledButton.icon(
                                        onPressed: () async {
                                          final collectionsToCheck = [
                                            'service_tickets',
                                            'tickets',
                                            'services',
                                          ];
                                          DocumentReference? docRef;
                                          for (final colName
                                              in collectionsToCheck) {
                                            final col = FirebaseFirestore.instance
                                                .collection(colName);
                                            final directDoc = await col
                                                .doc(tiket.kodeUnik)
                                                .get();
                                            if (directDoc.exists) {
                                              docRef = directDoc.reference;
                                              break;
                                            }
                                            final query = await col
                                                .where(
                                                  'kodeUnik',
                                                  isEqualTo: tiket.kodeUnik,
                                                )
                                                .limit(1)
                                                .get();
                                            if (query.docs.isNotEmpty) {
                                              docRef = query.docs.first.reference;
                                              break;
                                            }
                                          }
                                          if (docRef != null) {
                                            await denganProses(
                                              context,
                                              () => docRef!.update({
                                                'statusPembayaran': 'lunas',
                                                'updatedAt':
                                                    FieldValue.serverTimestamp(),
                                              }),
                                              pesan: 'Menyimpan...',
                                              tampilGagal: true,
                                            );
                                          }
                                        },
                                        style: FilledButton.styleFrom(
                                          backgroundColor: const Color(0xFF059669),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.check_circle_rounded,
                                          size: 18,
                                        ),
                                        label: const Text(
                                          'Tandai Lunas (Cash Diterima)',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ] else if (step == 6 &&
                                tiket.sumberLayanan != 'go_service_ditempat' &&
                                tiket.statusPembayaran != 'lunas' &&
                                tiket.statusPembayaran !=
                                    'menunggu_verifikasi') ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: warnaPeran(const Color(0xFFEFF6FF)),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: warnaPeran(const Color(0xFFBFDBFE)),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.hourglass_top_rounded,
                                      color: warnaPeran(const Color(0xFF1D4ED8)),
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Menunggu customer memilih metode pembayaran (QRIS / Cash).',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: warnaPeran(const Color(0xFF1E3A8A)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
    
                            if (step == 7 &&
                                tiket.sumberLayanan != 'go_service_ditempat')
                              _PanelKonfirmasiPengambilan(
                                kodeUnik: tiket.kodeUnik,
                                firestoreService: firestoreService,
                              )
                            else if (step == 7 &&
                                tiket.sumberLayanan == 'go_service_ditempat')
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFF6EE7B7),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: Color(0xFF059669),
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Servis selesai di rumah — perangkat telah diserahkan langsung.',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF065F46),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
    
                            const SizedBox(height: 12),
    
                            // TOMBOL KEDUA: KIRIM EMAIL
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: OutlinedButton.icon(
                                onPressed: onKirimEmail,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.92,
                                  ),
                                  foregroundColor: warnaPeran(const Color(0xFF0A66E8)),
                                  side: BorderSide(
                                    color: warnaPeran(const Color(0xFF0A66E8)),
                                    width: 1.4,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  elevation: 0,
                                ),
                                icon: const Icon(Icons.email_rounded, size: 20),
                                label: const Text(
                                  'Kirim Email',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
  
                  // FOOTER LOGO iFixTracker MENEMPEL DI PALING BAWAH
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: warnaPeran(const Color(0xFF0A66E8)),
                            boxShadow: [
                              BoxShadow(
                                color: warnaPeran(const Color(0xFF0A66E8))
                                    .withValues(alpha: 0.30),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.settings_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'iFixTracker',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: warnaPeran(const Color(0xFF0A2540)),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modernInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: warnaPeran(const Color(0xFFEAF3FF)),
            ),
            child: Icon(icon, color: warnaPeran(const Color(0xFF0A66E8)), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: warnaPeran(const Color(0xFF0A2540)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dividerThin() {
    return Padding(
      padding: EdgeInsets.only(left: 58),
      child: Divider(height: 1, color: warnaPeran(const Color(0xFFF1F5F9))),
    );
  }

  Widget _gradientPillButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [warnaPeran(const Color(0xFF005BEA)), warnaPeran(const Color(0xFF00A8FF))],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: warnaPeran(const Color(0xFF0072FF)).withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
