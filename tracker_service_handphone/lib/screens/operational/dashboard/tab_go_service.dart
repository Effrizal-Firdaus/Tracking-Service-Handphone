part of 'unified_dashboard.dart';

// ignore_for_file: invalid_use_of_protected_member

extension TabGoService on _UnifiedDashboardState {
  // TAB 2: PESANAN GO SERVICE (Kartu Terpisah & Modern)
  Widget _buildTabGoService(bool isAdmin) {
    return StreamBuilder<List<GoServiceModel>>(
      stream: _firestoreService.streamPesananGoService(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('ERROR: ${snapshot.error}'));
        }
        if (snapshot.hasError) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFCA5A5)),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFDC2626),
                  size: 36,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Gagal Memuat Data Go Service',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF991B1B),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF7F1D1D),
                  ),
                ),
              ],
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final list = (snapshot.data ?? []).where((g) {
          final st = g.statusPesanan.toLowerCase();
          return !g.isArchived && st != 'eskalasi_bengkel';
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul Section
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 4.5,
                    height: 20,
                    decoration: BoxDecoration(
                      color: warnaPeran(const Color(0xFF1565C0)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Pesanan Go Service',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: warnaPeran(const Color(0xFF0A2540)),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: warnaPeran(const Color(0xFFDBEAFE)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${list.length} Pesanan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: warnaPeran(const Color(0xFF1D4ED8)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (list.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Center(
                  child: Text(
                    'Belum ada pesanan Go Service.',
                    style: TextStyle(color: Color(0xFF6B819C)),
                  ),
                ),
              )
            else
              // Setiap Pesanan Menjadi 1 Kartu Terpisah yang Modern
              ...list.indexed.map(
                (e) => MunculBerurutan(
                  key: ValueKey(e.$2.id),
                  urutan: e.$1 < 5 ? e.$1 : 5,
                  child: _buildGoServiceModernCard(e.$2),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildGoServiceModernCard(GoServiceModel item) {
    final status = item.statusPesanan.toLowerCase();
    final Color badgeBg = status == 'menunggu'
        ? const Color(0xFFFEF3C7)
        : status == 'dikonfirmasi'
        ? const Color(0xFFDCFCE7)
        : status == 'ditolak'
        ? const Color(0xFFFEE2E2)
        : warnaPeran(const Color(0xFFDBEAFE));
    final Color badgeText = status == 'menunggu'
        ? const Color(0xFFB45309)
        : status == 'dikonfirmasi'
        ? const Color(0xFF15803D)
        : status == 'ditolak'
        ? const Color(0xFFDC2626)
        : warnaPeran(const Color(0xFF1D4ED8));
    final String badgeLabel = status.replaceAll('_', ' ').toUpperCase();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: status == 'ditolak'
              ? const Color(0xFFFECACA)
              : status == 'dikonfirmasi'
              ? const Color(0xFFBBF7D0)
              : warnaPeran(const Color(0xFFDBEAFE)),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: warnaPeran(const Color(0xFF0D47A1)).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kartu: Ikon + Nama & Tipe HP + Badge Status
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [warnaPeran(const Color(0xFF2563EB)), warnaPeran(const Color(0xFF1E3A8A))],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.smartphone_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.namaLengkap,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: warnaPeran(const Color(0xFF0A2540)),
                      ),
                    ),
                    Text(
                      item.modelHp,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: badgeText,
                  ),
                ),
              ),
            ],
          ),
          Divider(height: 22, color: warnaPeran(const Color(0xFFE2E8F0))),

          // Detail Keluhan & Alamat
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.build_circle_outlined,
                size: 16,
                color: warnaPeran(const Color(0xFF2563EB)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.keluhan,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF334155),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _bukaGoogleMaps(item.alamatLengkap),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: warnaPeran(const Color(0xFFEFF6FF)),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: warnaPeran(const Color(0xFFBFDBFE))),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 17,
                    color: warnaPeran(const Color(0xFF1565C0)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.alamatLengkap,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: warnaPeran(const Color(0xFF1E3A8A)),
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 15,
                    color: warnaPeran(const Color(0xFF1565C0)),
                  ),
                ],
              ),
            ),
          ),

          // Tombol Aksi untuk Status MENUNGGU (Kiri: Tolak | Kanan: Konfirmasi)
          if (status == 'menunggu') ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _bukaDialogTolakGoService(item),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC2626),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 17),
                    label: const Text(
                      'Tolak',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: () async {
                      if (item.id == null || item.id!.isEmpty) return;
                      try {
                        await denganProses(
                          context,
                          () => _firestoreService.updateStatusGoService(
                            item.id!,
                            'dikonfirmasi',
                          ),
                          pesan: 'Menyimpan...',
                        );

                        final emailTerkirim = item.email.isNotEmpty
                            ? await EmailService.kirimStatusGoService(
                                emailPelanggan: item.email,
                                namaPelanggan: item.namaLengkap,
                                modelHp: item.modelHp,
                                alamat: item.alamatLengkap,
                                kodeAntrian:
                                    (item.kodeAntrian != null &&
                                        item.kodeAntrian!.isNotEmpty)
                                    ? item.kodeAntrian!
                                    : (item.id ?? '-'),
                                keluhan: item.keluhan,
                                isDikonfirmasi: true,
                              )
                            : false;

                        if (!mounted) return;
                        _showTopToast(
                          title: 'Pesanan Dikonfirmasi',
                          message: emailTerkirim
                              ? 'Email konfirmasi telah dikirim ke ${item.email}.'
                              : 'Pesanan ${item.namaLengkap} dikonfirmasi.',
                          icon: Icons.check_circle_rounded,
                          accentColor: const Color(0xFF059669),
                          bgTint: const Color(0xFFECFDF5),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        _showTopToast(
                          title: 'Gagal Mengonfirmasi',
                          message: '$e',
                          icon: Icons.error_outline_rounded,
                          accentColor: const Color(0xFFDC2626),
                          bgTint: const Color(0xFFFEF2F2),
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: warnaPeran(const Color(0xFF1565C0)),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text(
                      'Konfirmasi',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Tombol Aksi untuk Status DIKONFIRMASI (Kiri: Selesai di Rumah | Kanan: Bawa ke Konter)
          if (status == 'dikonfirmasi') ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      if (item.id == null || item.id!.isEmpty) return;
                      final kodeBooking =
                          (item.kodeAntrian != null &&
                              item.kodeAntrian!.isNotEmpty)
                          ? item.kodeAntrian!
                          : (item.id ?? '');

                      String kodeUnik = '';
                      final ok = await _jalankanAman(() async {
                        kodeUnik = await denganProses(
                          context,
                          () => _firestoreService
                              .buatTiketLangsungPembayaran(
                                goServiceDocId: item.id!,
                                kodeBooking: kodeBooking,
                                namaPelanggan: item.namaLengkap,
                                emailPelanggan: item.email,
                                noHp: item.noHp,
                                alamat: item.alamatLengkap,
                                modelHp: item.modelHp,
                                keluhanAwal: item.keluhan,
                              ),
                          pesan: 'Menyimpan...',
                        );
                      });
                      if (!ok) return;
                      // Langsung pindah ke Tab Tiket Servis -> Filter Tahap 6 (Pembayaran)
                      setState(() {
                        _selectedTab = 0;
                        _selectedStepFilter = 6;
                      });
                      _showTopToast(
                        title: 'Masuk ke Tahap Pembayaran',
                        message:
                            'Tiket $kodeUnik siap dibayar di Tahap 6 (Pembayaran).',
                        icon: Icons.payments_rounded,
                        accentColor: const Color(0xFF059669),
                        bgTint: const Color(0xFFECFDF5),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: warnaPeran(const Color(0xFF0F295C)),
                      side: BorderSide(color: warnaPeran(const Color(0xFF93C5FD))),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.home_outlined, size: 17),
                    label: const Text(
                      'Selesai di Rumah',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      _namaCtrl.text = item.namaLengkap;
                      _emailCtrl.text = item.email;
                      _hpCtrl.text = item.noHp;
                      _alamatCtrl.text = item.alamatLengkap;
                      _modelCtrl.text = item.modelHp;
                      _keluhanCtrl.text = item.keluhan;
                      setState(() {
                        _linkedGoServiceId = item.id;
                        _selectedTab = 2;
                      });
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: warnaPeran(const Color(0xFF1565C0)),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.qr_code_2_rounded, size: 17),
                    label: const Text(
                      'Bawa ke Konter',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          // Tombol Arsipkan untuk Status DITOLAK / SELESAI / SELESAI DITEMPAT
          if (status == 'ditolak' ||
              status == 'selesai' ||
              status == 'selesai_ditempat') ...[
            const SizedBox(height: 14),
            Builder(
              builder: (_) {
                final bool sudahLunas =
                    (item.statusPembayaran ?? '').toLowerCase() == 'lunas';
                final bool bisaDiarsip =
                    status == 'ditolak' ||
                    status == 'selesai' ||
                    (status == 'selesai_ditempat' && sudahLunas);

                return SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: !bisaDiarsip
                        ? null
                        : () async {
                            if (item.id == null || item.id!.isEmpty) return;
                            try {
                              final db = FirebaseFirestore.instance;
                              final batch = db.batch();
                              final now = FieldValue.serverTimestamp();

                              // 1. Arsipkan dokumen di koleksi go_services
                              final goRef =
                                  db.collection('go_services').doc(item.id);
                              batch.update(goRef, {
                                'isArchived': true,
                                'archivedAt': now,
                              });

                              // 2. Arsipkan juga tiket pasangannya di koleksi services
                              // agar langsung hilang dari Tahap 7 (Siap Diambil/Diantar)
                              final tiketSnap = await db
                                  .collection('services')
                                  .where('goServiceDocId', isEqualTo: item.id)
                                  .get();
                              for (final doc in tiketSnap.docs) {
                                batch.update(doc.reference, {
                                  'isArchived': true,
                                  'archivedAt': now,
                                });
                              }

                              await denganProses(
                                context,
                                () => batch.commit(),
                                pesan: 'Menyimpan...',
                              );
                              if (!mounted) return;
                              _showTopToast(
                                title: 'Berhasil Diarsipkan',
                                message:
                                    'Pesanan Go Service ${item.namaLengkap} dipindahkan ke Arsip.',
                                icon: Icons.inventory_2_rounded,
                                accentColor: warnaPeran(const Color(0xFF1565C0)),
                                bgTint: warnaPeran(const Color(0xFFEFF6FF)),
                              );
                            } catch (e) {
                              if (!mounted) return;
                              _showTopToast(
                                title: 'Gagal Mengarsipkan',
                                message: '$e',
                                icon: Icons.error_outline_rounded,
                                accentColor: const Color(0xFFDC2626),
                                bgTint: const Color(0xFFFEF2F2),
                              );
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: warnaPeran(const Color(0xFF1565C0)),
                      disabledBackgroundColor: warnaPeran(const Color(0xFFE2E8F0)),
                      disabledForegroundColor: const Color(0xFF64748B),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: Icon(
                      bisaDiarsip
                          ? Icons.inventory_2_rounded
                          : Icons.hourglass_top_rounded,
                      size: 17,
                    ),
                    label: Text(
                      bisaDiarsip
                          ? 'Arsipkan'
                          : 'Arsipkan (Menunggu Pembayaran)',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================================
  // 3. FUNGSI DIALOG TOLAK PESANAN GO SERVICE (Dengan Alasan Opsional)
  // =========================================================================
  void _bukaDialogTolakGoService(GoServiceModel item) {
    final alasanCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Tolak Pesanan Go Service',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: warnaPeran(const Color(0xFF0A2540)),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pesanan dari ${item.namaLengkap} (${item.modelHp}) akan ditandai sebagai ditolak dan tetap tersimpan di riwayat.',
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: alasanCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Alasan penolakan (opsional)',
                hintText: 'Contoh: Teknisi tidak tersedia hari ini',
                filled: true,
                fillColor: warnaPeran(const Color(0xFFF8FAFC)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            onPressed: () async {
              final alasan = alasanCtrl.text.trim();
              Navigator.pop(ctx);
              final ok = await _jalankanAman(
                () => denganProses(
                  context,
                  () => _firestoreService.updateStatusGoService(
                    item.id!,
                    'ditolak',
                  ),
                  pesan: 'Menyimpan...',
                ),
              );
              if (!ok) return;

              final emailTerkirim = item.email.isNotEmpty
                  ? await EmailService.kirimStatusGoService(
                      emailPelanggan: item.email,
                      namaPelanggan: item.namaLengkap,
                      modelHp: item.modelHp,
                      alamat: item.alamatLengkap,
                      kodeAntrian:
                          (item.kodeAntrian != null &&
                              item.kodeAntrian!.isNotEmpty)
                          ? item.kodeAntrian!
                          : (item.id ?? '-'),
                      keluhan: item.keluhan,
                      isDikonfirmasi: false,
                      alasanPenolakan: alasan,
                    )
                  : false;

              if (!mounted) return;
              _showTopToast(
                title: 'Pesanan Go Service Ditolak',
                message: emailTerkirim
                    ? 'Email penolakan telah dikirim ke ${item.email}.'
                    : 'Pesanan ${item.namaLengkap} ditolak${alasan.isNotEmpty ? ' ($alasan)' : ''}.',
                icon: Icons.cancel_rounded,
                accentColor: const Color(0xFFDC2626),
                bgTint: const Color(0xFFFEF2F2),
              );
            },
            child: const Text('Ya, Tolak'),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 4. FUNGSI DIALOG PEMBAYARAN GO SERVICE (SELESAI DI RUMAH: CASH / QRIS)
  // =========================================================================
  Future<void> _tampilkanDialogPembayaranDitempat(GoServiceModel item) async {
    final biayaController = TextEditingController();
    final catatanController = TextEditingController();
    String metodeDipilih = 'cash'; // default: cash
    bool isSaving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Row(
              children: [
                Icon(Icons.payments_rounded, color: warnaPeran(const Color(0xFF1D4ED8))),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pembayaran di Tempat',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kode Booking: ${(item.kodeAntrian != null && item.kodeAntrian!.isNotEmpty) ? item.kodeAntrian! : (item.id ?? '-')}\nPelanggan: ${item.namaLengkap} (${item.modelHp})',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: biayaController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FormatRibuan()],
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Total Biaya (Rp)',
                      hintText: 'Contoh: 150.000',
                      prefixIcon: const Icon(Icons.money_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: catatanController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Catatan Perbaikan (Opsional)',
                      hintText: 'Contoh: Ganti baterai & bersihkan port',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Pilih Metode Pembayaran:',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Cash (Tunai)')),
                          selected: metodeDipilih == 'cash',
                          onSelected: (_) =>
                              setDialogState(() => metodeDipilih = 'cash'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('QRIS')),
                          selected: metodeDipilih == 'qris',
                          onSelected: (_) =>
                              setDialogState(() => metodeDipilih = 'qris'),
                        ),
                      ),
                    ],
                  ),
                  if (metodeDipilih == 'qris') ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: warnaPeran(const Color(0xFFF8FAFC)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Scan QRIS di bawah ini:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              'assets/images/qris_toko.png', // sesuaikan nama file QRIS kamu
                              height: 190,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'Gambar QRIS belum ditambahkan di assets/images/qris_toko.png',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        final rawBiaya = biayaController.text.replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        );
                        final int totalBiaya = int.tryParse(rawBiaya) ?? 0;

                        if (totalBiaya <= 0) {
                          _showTopToast(
                            title: 'Nominal Belum Valid',
                            message: 'Masukkan total biaya lebih dari 0.',
                            icon: Icons.warning_amber_rounded,
                            accentColor: const Color(0xFFDC2626),
                            bgTint: const Color(0xFFFEF2F2),
                          );
                          return;
                        }

                        setDialogState(() => isSaving = true);
                        try {
                          await denganProses(
                            context,
                            () => _firestoreService.selesaikanGoServiceDitempat(
                              docId: item.id!,
                              totalBiaya: totalBiaya,
                              metodePembayaran: metodeDipilih,
                              catatanPerbaikan: catatanController.text.trim(),
                            ),
                            pesan: 'Menyimpan...',
                            tampilGagal: true,
                          );
                          if (!mounted) return;
                          Navigator.pop(ctx);
                          _showTopToast(
                            title: 'Pembayaran Lunas!',
                            message:
                                'Servis ${item.namaLengkap} selesai di rumah (${metodeDipilih.toUpperCase()}).',
                            icon: Icons.check_circle_rounded,
                            accentColor: const Color(0xFF059669),
                            bgTint: const Color(0xFFECFDF5),
                          );
                        } finally {
                          if (mounted) setDialogState(() => isSaving = false);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  foregroundColor: Colors.white,
                ),
                child: isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text('Konfirmasi Lunas (${metodeDipilih.toUpperCase()})'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _bukaGoogleMaps(String alamat) async {
    final encodedAlamat = Uri.encodeComponent(alamat.trim());
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$encodedAlamat',
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      _showTopToast(
        title: 'Gagal Membuka Maps',
        message: 'Pastikan aplikasi Google Maps atau browser tersedia.',
        icon: Icons.location_off_rounded,
        accentColor: const Color(0xFFDC2626),
        bgTint: const Color(0xFFFEF2F2),
      );
    }
  }
}
