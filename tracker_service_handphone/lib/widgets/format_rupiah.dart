import 'package:flutter/services.dart';

/// Menampilkan titik ribuan saat mengetik: 150000 menjadi 150.000.
/// Bagian penyimpanan wajib membuang titik sebelum mengubah ke angka.
class FormatRibuan extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue lama,
    TextEditingValue baru,
  ) {
    final bukanAngka = RegExp(r'[^0-9]');
    final angka = baru.text.replaceAll(bukanAngka, '');
    final hasil = _titik(angka);

    // Jaga posisi kursor berdasarkan jumlah angka di kirinya
    final batas = baru.selection.end.clamp(0, baru.text.length);
    var sisa = baru.text.substring(0, batas).replaceAll(bukanAngka, '').length;
    var posisi = 0;
    while (posisi < hasil.length && sisa > 0) {
      if (hasil[posisi] != '.') sisa--;
      posisi++;
    }

    return TextEditingValue(
      text: hasil,
      selection: TextSelection.collapsed(offset: posisi),
    );
  }

  String _titik(String angka) {
    final b = StringBuffer();
    for (var i = 0; i < angka.length; i++) {
      if (i > 0 && (angka.length - i) % 3 == 0) b.write('.');
      b.write(angka[i]);
    }
    return b.toString();
  }
}
