part of 'unified_dashboard.dart';

// ignore_for_file: invalid_use_of_protected_member

extension TabTiket on _UnifiedDashboardState {
  // TAB 1: FILTER PER LANGKAH (1 s.d. 7) + PENCARIAN + DAFTAR TIKET
  Widget _buildTabDaftarTiket(bool isAdmin) {
    return StreamBuilder<List<ServiceTicketModel>>(
      stream: _firestoreService.streamSemuaTiket(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Gagal memuat tiket: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final list = snapshot.data!.where((t) => !t.isArchived).toList();

        // Deteksi real-time pembayaran QRIS/Cash & pilihan Diambil/Diantar
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          for (final t in list) {
            final statusSekarang = t.statusPembayaran;
            final statusSebelumnya = _lastStatusPembayaran[t.kodeUnik];

            // Selalu perbarui catatan status pembayaran terakhir
            _lastStatusPembayaran[t.kodeUnik] = statusSekarang;

            // Catat juga pilihan metode pengambilan (diambil / diantar)
            final metodeSekarang = (t.metodePengambilan ?? '').toLowerCase();
            final metodeSebelumnya = _lastMetodePengambilan[t.kodeUnik];
            _lastMetodePengambilan[t.kodeUnik] = metodeSekarang;

            // Lewati saat pertama kali halaman dibuka
            if (metodeSebelumnya == null) continue;

            // 1. Notifikasi Pembayaran QRIS / Cash
            if (statusSekarang != statusSebelumnya) {
              final isQrisPending = statusSekarang == 'menunggu_verifikasi';
              final isCashPending = statusSekarang == 'bayar_di_akhir';

              if (isQrisPending || isCashPending) {
                _showTopToast(
                  title: isQrisPending
                      ? 'Pembayaran QRIS Masuk!'
                      : 'Pembayaran Cash Dipilih',
                  message: isQrisPending
                      ? 'Customer (${t.kodeUnik}) membayar dengan metode QRIS. Silakan cek & verifikasi.'
                      : 'Customer (${t.kodeUnik}) memilih bayar Cash saat serah terima.',
                  icon: isQrisPending
                      ? Icons.qr_code_2_rounded
                      : Icons.payments_rounded,
                  accentColor: isQrisPending
                      ? const Color(0xFFDC2626)
                      : const Color(0xFFD97706),
                  bgTint: isQrisPending
                      ? const Color(0xFFFEF2F2)
                      : const Color(0xFFFFFBEB),
                  durationSeconds: 5,
                );
              }
            }

            // 2. Notifikasi Pilihan Pengambilan (Diambil / Diantar)
            if (metodeSekarang != metodeSebelumnya &&
                (metodeSekarang == 'diambil' || metodeSekarang == 'diantar')) {
              final isDiambil = metodeSekarang == 'diambil';
              _showTopToast(
                title: isDiambil
                    ? 'Customer Memilih Ambil di Konter'
                    : 'Customer Memilih Diantar',
                message: isDiambil
                    ? '${t.namaPelanggan} (${t.kodeUnik}) akan mengambil perangkat di konter.'
                    : '${t.namaPelanggan} (${t.kodeUnik}) meminta perangkat diantar ke alamat.',
                icon: isDiambil
                    ? Icons.storefront_rounded
                    : Icons.delivery_dining_rounded,
                accentColor: const Color(0xFF6D28D9),
                bgTint: const Color(0xFFF5F3FF),
                durationSeconds: 5,
              );
            }
          }
        });

        // Hitung jumlah tiket per masing-masing tahap (1..7)
        final Map<int, int> countPerStep = {
          for (int i = 1; i <= 7; i++)
            i: list.where((t) => t.statusStep == i).length,
        };

        // Ambil label asli per tahap dari data tiket (fallback ke label default)
        String labelForStep(int step) {
          final found = list.where((t) => t.statusStep == step);
          if (found.isNotEmpty) return found.first.statusLabel;
          return 'Tahap $step';
        }

        // Filter daftar tiket: 1 ya 1, 2 ya 2, ..., 7 ya 7
        final filteredList = list.where((t) {
          final matchStep =
              _selectedStepFilter == 0 || t.statusStep == _selectedStepFilter;

          final q = _searchKeyword.trim().toLowerCase();
          final matchSearch =
              q.isEmpty ||
              t.kodeUnik.toLowerCase().contains(q) ||
              t.namaPelanggan.toLowerCase().contains(q) ||
              t.modelHp.toLowerCase().contains(q);

          return matchStep && matchSearch;
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === KOTAK PUTIH 1: HEADER, PENCARIAN, & FILTER 7 TAHAP ===
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: warnaPeran(const Color(0xFF0D47A1)).withValues(alpha: 0.06),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        width: 4.5,
                        height: 22,
                        decoration: BoxDecoration(
                          color: warnaPeran(const Color(0xFF1565C0)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedStepFilter == 0
                              ? 'Semua Tiket Servis'
                              : _labelForStep(_selectedStepFilter),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: warnaPeran(const Color(0xFF0A2540)),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: warnaPeran(const Color(0xFFEEF4FF)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${filteredList.length} Tiket',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: warnaPeran(const Color(0xFF1565C0)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Kolom Pencarian
                  TextField(
                    onChanged: (v) => setState(() => _searchKeyword = v),
                    decoration: InputDecoration(
                      hintText: 'Cari kode, nama, atau model HP...',
                      hintStyle: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF94A3B8),
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: Color(0xFF64748B),
                      ),
                      filled: true,
                      fillColor: warnaPeran(const Color(0xFFF1F5F9)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Bar Filter 7 Tahap
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _buildStepChip(
                          step: 0,
                          label: 'Semua',
                          count: list.length,
                        ),
                        for (int step = 1; step <= 7; step++)
                          _buildStepChip(
                            step: step,
                            label: _labelForStep(step),
                            count: countPerStep[step] ?? 0,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // === DAFTAR KARTU TIKET (TERPISAH DI LUAR KOTAK PUTIH) ===
            if (filteredList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(
                    _searchKeyword.isNotEmpty
                        ? 'Tidak ada tiket yang cocok dengan "$_searchKeyword".'
                        : _selectedStepFilter == 0
                        ? 'Belum ada tiket servis.'
                        : 'Belum ada tiket di Tahap $_selectedStepFilter.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF6B819C),
                    ),
                  ),
                ),
              )
            else
              ...filteredList.indexed.map(
                (e) => MunculBerurutan(
                  key: ValueKey(e.$2.kodeUnik),
                  urutan: e.$1 < 5 ? e.$1 : 5,
                  child: EfekTekan(child: _buildTiketCard(e.$2)),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildStepChip({
    required int step,
    required String label,
    required int count,
  }) {
    final bool isActive = _selectedStepFilter == step;
    final Color activeColor = step == 7
        ? const Color(0xFF16A34A)
        : step == 6
        ? const Color(0xFFEA580C)
        : step == 1
        ? const Color(0xFFD97706)
        : warnaPeran(const Color(0xFF1565C0));

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => setState(() => _selectedStepFilter = step),
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? activeColor : warnaPeran(const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? activeColor : warnaPeran(const Color(0xFFE2E8F0)),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isActive ? Colors.white : const Color(0xFF334155),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.white.withValues(alpha: 0.25)
                      : warnaPeran(const Color(0xFFE2E8F0)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: isActive ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subLabel,
    required IconData icon,
    required Color iconBg,
    required List<Color> cardColors,
    required Color waveColor,
    required Color subColor,
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: cardColors,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? iconBg : Colors.transparent,
                width: isSelected ? 2 : 0,
              ),
              boxShadow: [
                BoxShadow(
                  color: iconBg.withValues(alpha: isSelected ? 0.25 : 0.12),
                  blurRadius: isSelected ? 12 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: CustomPaint(
                    size: const Size(double.infinity, 42),
                    painter: _StatCardWavePainter(waveColor),
                  ),
                ),
                Positioned(
                  right: -14,
                  top: -14,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconBg.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 8,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: iconBg,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: iconBg.withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(icon, color: Colors.white, size: 22),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: warnaPeran(const Color(0xFF0A2540)),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: warnaPeran(const Color(0xFF334E68)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: subColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // KARTU TIKET MODERN (3 Baris Rapi + Badge Sumber Layanan)
  Widget _buildTiketCard(ServiceTicketModel tiket) {
    final bool isSelesai = tiket.statusStep >= 7;
    final bool isMenunggu = tiket.statusStep == 1;
    final bool perluVerifikasiQris =
        tiket.statusPembayaran == 'menunggu_verifikasi';
    final bool bayarCash = tiket.statusPembayaran == 'bayar_di_akhir';
    final String metode = (tiket.metodePengambilan ?? '').toLowerCase();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('services')
          .doc(tiket.kodeUnik)
          .snapshots(),
      builder: (context, snap) {
        final docData = snap.data?.data();
        final String statusAmbil = (docData?['statusPengambilan'] ?? '')
            .toString()
            .toLowerCase();
        final String pesanAdmin = (docData?['pesanAdminPengambilan'] ?? '')
            .toString()
            .trim();

        // Tanda seru kuning HANYA muncul jika belum terkirim / belum selesai
        final bool sudahDibalasAdmin =
            (statusAmbil == 'terkirim' || statusAmbil == 'selesai') &&
            pesanAdmin.isNotEmpty;
        final bool perluBalasPengambilan =
            snap.hasData &&
            tiket.statusStep == 7 &&
            (metode == 'diambil' || metode == 'diantar') &&
            !sudahDibalasAdmin;

        final Color badgeBg = perluVerifikasiQris
            ? const Color(0xFFFEE2E2)
            : perluBalasPengambilan
            ? const Color(0xFFFEF3C7)
            : bayarCash
            ? const Color(0xFFFEF3C7)
            : isSelesai
            ? const Color(0xFFDCFCE7)
            : isMenunggu
            ? const Color(0xFFFEF3C7)
            : warnaPeran(const Color(0xFFDCEBFF));
        final Color badgeText = perluVerifikasiQris
            ? const Color(0xFFDC2626)
            : perluBalasPengambilan
            ? const Color(0xFFB45309)
            : bayarCash
            ? const Color(0xFFB45309)
            : isSelesai
            ? const Color(0xFF15803D)
            : isMenunggu
            ? const Color(0xFFB45309)
            : warnaPeran(const Color(0xFF1565C0));
        final String badgeLabel = perluVerifikasiQris
            ? 'Perlu Dicek!'
            : perluBalasPengambilan
            ? (metode == 'diantar' ? 'Minta Diantar!' : 'Minta Diambil!')
            : bayarCash
            ? 'Bayar Cash'
            : isSelesai
            ? 'Selesai'
            : isMenunggu
            ? 'Menunggu'
            : 'Dalam Proses';

        // Badge sumber layanan (Konter / Go Service Konter / Go Service Di Rumah)
        final String sumber = tiket.sumberLayanan;
        final Color sumberBg = sumber == 'go_service_ditempat'
            ? const Color(0xFFDCFCE7)
            : (sumber == 'go_service_konter' || sumber == 'go_service')
            ? const Color(0xFFF3E8FF)
            : warnaPeran(const Color(0xFFE0F2FE));
        final Color sumberText = sumber == 'go_service_ditempat'
            ? const Color(0xFF15803D)
            : (sumber == 'go_service_konter' || sumber == 'go_service')
            ? const Color(0xFF7E22CE)
            : warnaPeran(const Color(0xFF0369A1));
        final String sumberLabel = sumber == 'go_service_ditempat'
            ? 'Go Service • Di Rumah'
            : (sumber == 'go_service_konter' || sumber == 'go_service')
            ? 'Go Service • Konter'
            : 'Konter';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: warnaPeran(const Color(0xFFEAF1FB))),
            boxShadow: [
              BoxShadow(
                color: warnaPeran(const Color(0xFF0D47A1)).withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.push(
                context,
                RuteSamping(
                  builder: (_) => DetailTiketPage(
                    tiket: tiket,
                    firestoreService: _firestoreService,
                    onKirimEmail: () => _kirimEmailTiket(tiket),
                    onInputPengecekan: () => _bukaDialogPengecekan(tiket),
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    // Thumbnail HP Modern + Badge Tanda Seru (!)
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 50,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [warnaPeran(const Color(0xFFF3F7FF)), warnaPeran(const Color(0xFFE2ECFF))],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.smartphone_rounded,
                            color: warnaPeran(const Color(0xFF1565C0)),
                            size: 30,
                          ),
                        ),
                        if (perluBalasPengambilan)
                          Positioned(
                            right: -6,
                            top: -6,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.warning_rounded,
                                color: Color(0xFFF59E0B),
                                size: 22,
                              ),
                            ),
                          )
                        else if (perluVerifikasiQris || bayarCash)
                          Positioned(
                            right: -4,
                            top: -4,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: perluVerifikasiQris
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFFD97706),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  '!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),

                    // Detail Tiket 3 Baris + Badge Sumber
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  tiket.kodeUnik,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: warnaPeran(const Color(0xFF0A2540)),
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                              TombolSalin(tiket.kodeUnik, ukuran: 15),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: sumberBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  sumberLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: sumberText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${tiket.modelHp} • ${tiket.statusLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF4A607A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.person_outline_rounded,
                                size: 13.5,
                                color: Color(0xFF6B819C),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  tiket.namaPelanggan,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF5A6B82),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 12,
                                color: Color(0xFF6B819C),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Tahap ${tiket.statusStep}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF5A6B82),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Badge Status Kapsul + Panah Kanan '>'
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badgeLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: badgeText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Bottom Sheet Aksi saat Kartu Tiket Diklik
  void _bukaAksiTiketSheet(ServiceTicketModel tiket) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: warnaPeran(const Color(0xFFD3DFEF)),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${tiket.kodeUnik} • ${tiket.modelHp}',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: warnaPeran(const Color(0xFF0A2540)),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pelanggan: ${tiket.namaPelanggan} (${tiket.noHp})',
              style: const TextStyle(fontSize: 13, color: Color(0xFF5A6B82)),
            ),
            const SizedBox(height: 4),
            Text(
              'Status: Tahap ${tiket.statusStep} - ${tiket.statusLabel}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: warnaPeran(const Color(0xFF1565C0)),
              ),
            ),
            const Divider(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    _showTopToast(
                      title: 'Mengirim Email...',
                      message:
                          'Sedang meneruskan ${tiket.kodeUnik} ke ${tiket.emailPelanggan}',
                      icon: Icons.schedule_send_rounded,
                      accentColor: warnaPeran(const Color(0xFF1D4ED8)),
                      bgTint: warnaPeran(const Color(0xFFEFF6FF)),
                    );

                    final berhasil = await EmailService.teruskanKodeKeEmail(
                      emailPelanggan: tiket.emailPelanggan,
                      namaPelanggan: tiket.namaPelanggan,
                      modelHp: tiket.modelHp,
                      kodeUnik: tiket.kodeUnik,
                      keluhan: tiket.keluhanAwal,
                    );

                    if (!mounted) return;
                    if (berhasil) {
                      _resetFormBuatKode();
                      _showTopToast(
                        title: 'Berhasil Dikirim ke Email',
                        message:
                            'Kode Unik ${tiket.kodeUnik} telah berhasil dikirim ke ${tiket.emailPelanggan}.',
                        icon: Icons.mark_email_read_rounded,
                        accentColor: const Color(0xFF059669),
                        bgTint: const Color(0xFFECFDF5),
                      );
                    } else {
                      _showTopToast(
                        title: 'Gagal Mengirim Email',
                        message: 'Periksa koneksi internet atau konfigurasi EmailJS Anda.',
                        icon: Icons.error_outline_rounded,
                        accentColor: const Color(0xFFDC2626),
                        bgTint: const Color(0xFFFEF2F2),
                      );
                    }
                  },
                  icon: const Icon(Icons.email_outlined, size: 18),
                  label: const Text('Kirim Kode ke Email'),
                ),
                if (tiket.statusStep == 1)
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _jalankanAman(
                        () => denganProses(
                          this.context,
                          () => _firestoreService.updateTahapServis(
                            tiket.kodeUnik,
                            2,
                          ),
                          pesan: 'Menyimpan...',
                        ),
                      );
                    },
                    child: const Text('Mulai Pengecekan (Tahap 2)'),
                  ),
                if (tiket.statusStep == 2)
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _bukaDialogPengecekan(tiket);
                    },
                    child: const Text('Input Biaya & Komponen'),
                  ),
                if (tiket.statusStep == 4)
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      denganProses(
                        this.context,
                        () => _firestoreService.updateTahapServis(tiket.kodeUnik, 5),
                        pesan: 'Menyimpan...',
                        tampilGagal: true,
                      );
                    },
                    child: const Text('Tandai Selesai (Tahap 5)'),
                  ),
                if (tiket.statusStep == 5)
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      denganProses(
                        this.context,
                        () => _firestoreService.updateTahapServis(tiket.kodeUnik, 6),
                        pesan: 'Menyimpan...',
                        tampilGagal: true,
                      );
                    },
                    child: const Text('Minta Pembayaran (Tahap 6)'),
                  ),
              ],
            ),
            if (tiket.statusStep == 6 &&
                tiket.statusPembayaran == 'menunggu_verifikasi') ...[
              const SizedBox(height: 16),
              Text(
                'Pelanggan mengonfirmasi bayar Rp ${tiket.rincianBiaya}. Validasi sekarang:',
                style: const TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      denganProses(
                        this.context,
                        () => _firestoreService.verifikasiPembayaranAdmin(
                          tiket.kodeUnik,
                          false,
                        ),
                        pesan: 'Menyimpan...',
                        tampilGagal: true,
                      );
                    },
                    child: const Text('Tidak Valid (Ulang)'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      denganProses(
                        this.context,
                        () => _firestoreService.verifikasiPembayaranAdmin(
                          tiket.kodeUnik,
                          true,
                        ),
                        pesan: 'Menyimpan...',
                        tampilGagal: true,
                      );
                    },
                    child: const Text('Valid (Lunas)'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _bukaDialogPengecekan(ServiceTicketModel tiket) {
    final kerusakanCtrl = TextEditingController();
    final komponenCtrl = TextEditingController();
    final biayaCtrl = TextEditingController();
    final hariCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hasil Pengecekan (${tiket.kodeUnik})',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: kerusakanCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Detail Kerusakan',
                ),
              ),
              TextField(
                controller: komponenCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Komponen Diganti (pisahkan koma)',
                ),
              ),
              TextField(
                controller: biayaCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FormatRibuan()],
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Total Biaya (Rp)',
                ),
              ),
              TextField(
                controller: hariCtrl,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Estimasi Hari Pengerjaan',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final komponenList = komponenCtrl.text
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();

              await denganProses(
                context,
                () => _firestoreService.simpanHasilPengecekan(
                  kodeUnik: tiket.kodeUnik,
                  detailKerusakan: kerusakanCtrl.text.trim(),
                  komponenDiganti: komponenList,
                  rincianBiaya: int.tryParse(
                      biayaCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
                    ) ?? 0,
                  estimasiHari: int.tryParse(hariCtrl.text.trim()) ?? 1,
                ),
                pesan: 'Menyimpan...',
                tampilGagal: true,
              );
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Kirim ke Pelanggan'),
          ),
        ],
      ),
    );
  }

  Future<void> _kirimEmailTiket(ServiceTicketModel tiket) async {
    _showTopToast(
      title: 'Mengirim Email...',
      message: 'Sedang meneruskan ${tiket.kodeUnik} ke ${tiket.emailPelanggan}',
      icon: Icons.schedule_send_rounded,
      accentColor: warnaPeran(const Color(0xFF1D4ED8)),
      bgTint: warnaPeran(const Color(0xFFEFF6FF)),
    );

    final berhasil = await EmailService.teruskanKodeKeEmail(
      emailPelanggan: tiket.emailPelanggan,
      namaPelanggan: tiket.namaPelanggan,
      modelHp: tiket.modelHp,
      kodeUnik: tiket.kodeUnik,
      keluhan: tiket.keluhanAwal,
    );

    if (!mounted) return;
    if (berhasil) {
      _showTopToast(
        title: 'Berhasil Dikirim ke Email',
        message:
            'Kode Unik ${tiket.kodeUnik} telah masuk ke ${tiket.emailPelanggan}.',
        icon: Icons.mark_email_read_rounded,
        accentColor: const Color(0xFF059669),
        bgTint: const Color(0xFFECFDF5),
      );
    } else {
      _showTopToast(
        title: 'Gagal Mengirim Email',
        message: 'Periksa koneksi internet atau konfigurasi EmailJS Anda.',
        icon: Icons.error_outline_rounded,
        accentColor: const Color(0xFFDC2626),
        bgTint: const Color(0xFFFEF2F2),
      );
    }
  }
}
