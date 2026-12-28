part of '../dashboard/unified_dashboard.dart';

class ArsipRiwayatPage extends StatefulWidget {
  final FirestoreService firestoreService;
  final Widget Function(ServiceTicketModel) buildTiketCard;

  const ArsipRiwayatPage({
    super.key,
    required this.firestoreService,
    required this.buildTiketCard,
  });

  @override
  State<ArsipRiwayatPage> createState() => _ArsipRiwayatPageState();
}

class _ArsipRiwayatPageState extends State<ArsipRiwayatPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _activeTab = 0; // 0 = Tiket Servis, 1 = Go Service

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // latar & footer tetap diam
      backgroundColor: warnaPeran(const Color(0xFFEFF6FF)),
      body: Stack(
        children: [
          // Motif Gelombang Bawah (pakai painter yang sudah ada)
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

          Column(
            children: [
              // HEADER GRADASI MODERN + MOTIF LINGKARAN & DOT GRID
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      warnaPeran(const Color(0xFF052766)),
                      warnaPeran(const Color(0xFF0D47A1)),
                      warnaPeran(const Color(0xFF1976D2)),
                    ],
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: warnaPeran(const Color(0x330D47A1)),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -35,
                      right: -30,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -25,
                      left: -30,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: warnaPeran(const Color(0xFF4FC3F7))
                              .withValues(alpha: 0.14),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 18,
                      top: 28,
                      child: CustomPaint(
                        size: const Size(52, 32),
                        painter: _HeaderDotGridPainter(),
                      ),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                InkWell(
                                  onTap: () => Navigator.pop(context),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.20,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.35,
                                        ),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Arsip & Riwayat',
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        'Jejak data pelanggan untuk garansi & komplain',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: warnaPeran(const Color(0xFFDBEAFE)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(
                                    Icons.inventory_2_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // SEARCH BAR (CARI NAMA / KODE UNIK)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: _searchController,
                                onChanged: (val) => setState(
                                  () => _searchQuery = val.trim().toLowerCase(),
                                ),
                                decoration: InputDecoration(
                                  hintText:
                                      'Cari nama pelanggan atau kode unik...',
                                  hintStyle: const TextStyle(
                                    fontSize: 13.5,
                                    color: Color(0xFF94A3B8),
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    color: warnaPeran(const Color(0xFF1976D2)),
                                  ),
                                  suffixIcon: _searchQuery.isNotEmpty
                                      ? IconButton(
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() => _searchQuery = '');
                                          },
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            color: Color(0xFF64748B),
                                            size: 19,
                                          ),
                                        )
                                      : null,
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 13,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // TAB KAPSUL MODERN
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  _buildTabPill(
                                    index: 0,
                                    icon: Icons.confirmation_number_rounded,
                                    label: 'Tiket Servis',
                                  ),
                                  const SizedBox(width: 4),
                                  _buildTabPill(
                                    index: 1,
                                    icon: Icons.delivery_dining_rounded,
                                    label: 'Go Service',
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
              ),

              // ISI DAFTAR ARSIP
              Expanded(
                child: RuangKeyboard(
                  child: _activeTab == 0
                      ? _buildArsipTiketList()
                      : _buildArsipGoServiceList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabPill({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isSelected = _activeTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _activeTab = index),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? warnaPeran(const Color(0xFF0D47A1)) : Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? warnaPeran(const Color(0xFF0D47A1)) : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArsipTiketList() {
    return StreamBuilder<List<ServiceTicketModel>>(
      stream: widget.firestoreService.streamSemuaTiket(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final archived = snapshot.data!.where((t) {
          if (!t.isArchived) return false;
          if (t.sumberLayanan == 'go_service_ditempat') return false;
          if (_searchQuery.isEmpty) return true;
          return t.namaPelanggan.toLowerCase().contains(_searchQuery) ||
              t.kodeUnik.toLowerCase().contains(_searchQuery);
        }).toList();

        if (archived.isEmpty) {
          return _buildEmptyState(
            _searchQuery.isEmpty
                ? 'Belum ada tiket servis yang diarsipkan.'
                : 'Tidak ditemukan arsip untuk "$_searchQuery".',
          );
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          itemCount: archived.length,
          itemBuilder: (_, i) => widget.buildTiketCard(archived[i]),
        );
      },
    );
  }

  Widget _buildArsipGoServiceList() {
    return StreamBuilder<List<GoServiceModel>>(
      stream: widget.firestoreService.streamPesananGoService(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final archivedGs = snapshot.data!.where((g) {
          if (!g.isArchived) return false;
          if (_searchQuery.isEmpty) return true;
          final nama = g.namaLengkap.toLowerCase();
          final kode = (g.kodeAntrian ?? g.id ?? '').toLowerCase();
          return nama.contains(_searchQuery) || kode.contains(_searchQuery);
        }).toList();

        if (archivedGs.isEmpty) {
          return _buildEmptyState(
            _searchQuery.isEmpty
                ? 'Belum ada riwayat Go Service.'
                : 'Tidak ditemukan Go Service untuk "$_searchQuery".',
          );
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          itemCount: archivedGs.length,
          itemBuilder: (_, i) {
            final item = archivedGs[i];
            final isDitolak = item.statusPesanan.toLowerCase() == 'ditolak';
            final kodeTampil =
                (item.kodeAntrian != null && item.kodeAntrian!.isNotEmpty)
                ? item.kodeAntrian!
                : (item.id ?? '-');

            final String statusRaw = item.statusPesanan.toLowerCase();
            final String statusLabel = statusRaw == 'ditolak'
                ? 'Ditolak'
                : statusRaw == 'selesai_ditempat'
                ? 'Selesai di Tempat'
                : 'Selesai';
            final Color accentColor = isDitolak
                ? const Color(0xFFDC2626)
                : const Color(0xFF059669);
            final Color softBg = isDitolak
                ? const Color(0xFFFEF2F2)
                : const Color(0xFFECFDF5);
            final Color borderTint = isDitolak
                ? const Color(0xFFFECACA)
                : const Color(0xFFA7F3D0);

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderTint, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Aksen Garis Warna di Sisi Kiri Kartu
                      Container(width: 5, color: accentColor),

                      // Isi Kartu
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Baris 1: Ikon + Nama Pelanggan + Badge Status Rapi
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: softBg,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Icon(
                                      isDitolak
                                          ? Icons.cancel_rounded
                                          : Icons.check_circle_rounded,
                                      color: accentColor,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.namaLengkap,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: warnaPeran(const Color(0xFF0A2540)),
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          item.modelHp,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: softBg,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: borderTint,
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: accentColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Divider(
                                  height: 1,
                                  color: warnaPeran(const Color(0xFFF1F5F9)),
                                ),
                              ),

                              // Baris 2: Chip Kode Antrian
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: warnaPeran(const Color(0xFFEFF6FF)),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.confirmation_number_rounded,
                                          size: 13,
                                          color: warnaPeran(const Color(0xFF1565C0)),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          kodeTampil,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: warnaPeran(const Color(0xFF1565C0)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Baris 3: Kotak Keluhan Lembut
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: warnaPeran(const Color(0xFFF8FAFC)),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.build_circle_outlined,
                                      size: 15,
                                      color: Color(0xFF64748B),
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        item.keluhan,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF334155),
                                          height: 1.35,
                                        ),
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
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(String pesan) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 40,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
