part of 'unified_dashboard.dart';

// ignore_for_file: invalid_use_of_protected_member

extension TabBuatKode on _UnifiedDashboardState {
  // TAB 3: FORM INPUT DATA & TERBITKAN KODE UNIK
  Widget _buildTabInputTiketBaru() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: warnaPeran(const Color(0xFF0D47A1)).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Form(
        key: _buatKodeFormKey,
        autovalidateMode: AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: warnaPeran(const Color(0xFF1565C0)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Input Data & Terbitkan Kode Unik',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: warnaPeran(const Color(0xFF0A2540)),
                    ),
                  ),
                ),
              ],
            ),
            if (_linkedGoServiceId != null)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Mode Eskalasi Go Service: Data otomatis terisi dari kunjungan rumah.',
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            _buildInputField(_namaCtrl, 'Nama Pelanggan', Icons.person_outline),
            const SizedBox(height: 12),
            _buildInputField(
              _emailCtrl,
              'Email Pelanggan',
              Icons.email_outlined,
              isEmail: true,
            ),
            const SizedBox(height: 12),
            _buildInputField(
              _hpCtrl,
              'No. HP',
              Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            _buildInputField(
              _alamatCtrl,
              'Alamat / Lokasi',
              Icons.location_on_outlined,
            ),
            const SizedBox(height: 12),
            _buildInputField(_modelCtrl, 'Model HP', Icons.smartphone_outlined),
            const SizedBox(height: 12),
            _buildInputField(
              _keluhanCtrl,
              'Keluhan Awal',
              Icons.build_outlined,
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: _terbitkanKodeUnik,
                style: FilledButton.styleFrom(
                  backgroundColor: _formHasError
                      ? const Color(0xFFDC2626)
                      : warnaPeran(const Color(0xFF1565C0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: Icon(
                  _formHasError
                      ? Icons.error_outline_rounded
                      : Icons.qr_code_rounded,
                ),
                label: Text(
                  _formHasError
                      ? 'Lengkapi Data di Atas'
                      : 'Generate Kode Unik',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isEmail = false,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      textInputAction: controller == _keluhanCtrl
          ? TextInputAction.done
          : TextInputAction.next,
      keyboardType:
          keyboardType ??
          (isEmail ? TextInputType.emailAddress : TextInputType.text),
      onChanged: (_) {
        if (_formHasError &&
            (_buatKodeFormKey.currentState?.validate() ?? false)) {
          setState(() => _formHasError = false);
        }
      },
      validator: (value) {
        final v = value?.trim() ?? '';
        if (v.isEmpty) return '$label wajib diisi';
        if (isEmail && !v.contains('@')) return 'Format email tidak valid';
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        errorText: (_formHasError && controller.text.trim().isEmpty)
            ? '$label wajib diisi'
            : (_formHasError &&
                  isEmail &&
                  !controller.text.trim().contains('@'))
            ? 'Format email tidak valid'
            : null,
        prefixIcon: Icon(icon, color: warnaPeran(const Color(0xFF1565C0)), size: 20),
        filled: true,
        fillColor: warnaPeran(const Color(0xFFF7FAFF)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: warnaPeran(const Color(0xFFD3DFEF))),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: warnaPeran(const Color(0xFF1565C0)), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8),
        ),
        errorStyle: const TextStyle(
          color: Color(0xFFDC2626),
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _terbitkanKodeUnik() async {
    final isValid =
        _namaCtrl.text.trim().isNotEmpty &&
        _emailCtrl.text.trim().isNotEmpty &&
        _emailCtrl.text.trim().contains('@') &&
        _hpCtrl.text.trim().isNotEmpty &&
        _alamatCtrl.text.trim().isNotEmpty &&
        _modelCtrl.text.trim().isNotEmpty &&
        _keluhanCtrl.text.trim().isNotEmpty;

    if (!isValid) {
      setState(() => _formHasError = true);

      _buatKodeErrorTimer?.cancel();
      _buatKodeErrorTimer = Timer(const Duration(seconds: 3), () {
        if (!mounted) return;
        setState(() => _formHasError = false);
      });

      _showTopToast(
        title: 'Data Belum Lengkap',
        message:
            'Harap isi semua kolom bertanda merah sebelum membuat kode unik.',
        icon: Icons.error_outline_rounded,
        accentColor: const Color(0xFFDC2626),
        bgTint: const Color(0xFFFEF2F2),
      );
      return;
    }

    _buatKodeErrorTimer?.cancel();
    setState(() => _formHasError = false);

    final nama = _namaCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final model = _modelCtrl.text.trim();
    final keluhan = _keluhanCtrl.text.trim();

        if (!await adaKoneksi(context)) return;

    final String kodeBaru;
    try {
      kodeBaru = await denganProses(
        context,
        () => _firestoreService.buatTiketService(
          namaPelanggan: nama,
          emailPelanggan: email,
          noHp: _hpCtrl.text.trim(),
          alamat: _alamatCtrl.text.trim(),
          modelHp: model,
          keluhanAwal: keluhan,
          sumberLayanan: _linkedGoServiceId != null ? 'go_service' : 'konter',
          goServiceDocId: _linkedGoServiceId,
        ),
        pesan: 'Menyimpan...',
      );
    } catch (e) {
      if (mounted) TopToast.gagal(context, 'Gagal membuat kode: $e');
      return;
    }

    _namaCtrl.clear();
    _emailCtrl.clear();
    _hpCtrl.clear();
    _alamatCtrl.clear();
    _modelCtrl.clear();
    _keluhanCtrl.clear();
    _buatKodeFormKey.currentState?.reset();
    setState(() {
      _linkedGoServiceId = null;
      _formHasError = false;
    });

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Kode Unik Terbit!',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Berikan kode berikut kepada pelanggan (foto atau kirim email):',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: warnaPeran(const Color(0xFFEAF3FF)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: SelectableText(
                      kodeBaru,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: warnaPeran(const Color(0xFF1565C0)),
                      ),
                    ),
                  ),
                  TombolSalin(kodeBaru),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetFormBuatKode();
            },
            child: const Text('Tutup'),
          ),
          if (email.isNotEmpty)
            FilledButton.icon(
              onPressed: () async {
                Navigator.pop(context);
                _resetFormBuatKode();

                _showTopToast(
                  title: 'Mengirim Email...',
                  message: 'Sedang meneruskan Kode Unik $kodeBaru ke $email',
                  icon: Icons.schedule_send_rounded,
                  accentColor: warnaPeran(const Color(0xFF1D4ED8)),
                  bgTint: warnaPeran(const Color(0xFFEFF6FF)),
                );

                final berhasil = await EmailService.teruskanKodeKeEmail(
                  emailPelanggan: email,
                  namaPelanggan: nama,
                  modelHp: model,
                  kodeUnik: kodeBaru,
                  keluhan: keluhan,
                );

                if (!mounted) return;
                if (berhasil) {
                  _resetFormBuatKode();
                  _showTopToast(
                    title: 'Berhasil Dikirim ke Email',
                    message:
                        'Kode Unik $kodeBaru telah berhasil dikirim ke $email.',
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
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
              ),
              icon: const Icon(Icons.forward_to_inbox_rounded),
              label: const Text('Teruskan ke Email'),
            ),
        ],
      ),
    );
  }

  void _resetFormBuatKode() {
    FocusManager.instance.primaryFocus?.unfocus();

    for (final ctrl in [
      _namaCtrl,
      _emailCtrl,
      _hpCtrl,
      _alamatCtrl,
      _modelCtrl,
      _keluhanCtrl,
    ]) {
      ctrl.value = TextEditingValue.empty;
    }

    if (mounted) {
      setState(() {
        _linkedGoServiceId = null;
        _formHasError = false;
        _selectedTab = 0;
      });
    }
  }
}
