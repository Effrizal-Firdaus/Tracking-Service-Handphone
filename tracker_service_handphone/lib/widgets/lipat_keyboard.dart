import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Pola tampilan seperti halaman Login:
/// keyboard tertutup = terkunci penuh; keyboard muncul = bagian atas
/// terlipat halus, dan bisa digeser turun untuk melihatnya lagi.
class LipatKeyboard extends StatefulWidget {
  const LipatKeyboard({
    super.key,
    required this.jarak,
    required this.builder,
    this.induk = const BouncingScrollPhysics(),
  });

  /// Jarak geser (px) dari terbuka penuh sampai terlipat.
  final double jarak;
  final ScrollPhysics induk;
  final Widget Function(BuildContext context, KendaliLipat kendali) builder;

  @override
  State<LipatKeyboard> createState() => _LipatKeyboardState();
}

class KendaliLipat {
  KendaliLipat._(this.lipat, this.fisika, this.geser);

  /// 0 = terbuka penuh, 1 = terlipat.
  final Animation<double> lipat;

  /// Pasang di SingleChildScrollView halaman.
  final ScrollPhysics fisika;

  /// Untuk bagian atas yang berada di luar area scroll.
  final void Function(DragUpdateDetails) geser;
}

class _LipatKeyboardState extends State<LipatKeyboard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final KendaliLipat _kendali = KendaliLipat._(
    _anim,
    _FisikaLipat(
      lipat: _anim,
      jarak: widget.jarak,
      aktif: () => _muncul,
      parent: widget.induk,
    ),
    (d) {
      if (_muncul) _anim.value -= d.delta.dy / widget.jarak;
    },
  );
  bool _muncul = false;
  Widget? _isi;

  /// Ruang di atas kolom aktif supaya judul kolomnya ikut terlihat.
  static const double _ruangJudul = 64;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_saatFokusPindah);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final muncul = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (muncul == _muncul) return;
    _muncul = muncul;
    _gerakkan(muncul);
  }

  Future<void> _gerakkan(bool muncul) async {
    // Saat keyboard baru muncul, tunggu layar selesai menata ulang dulu.
    // Tanpa jeda ini animasinya terlewat dan gambar tampak hilang mendadak.
    if (muncul) await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!mounted || muncul != _muncul) return;
    await _anim.animateTo(muncul ? 1 : 0, curve: Curves.easeInOut);
    _tampilkanFokus();
  }

  void _saatFokusPindah() {
    Future<void>.delayed(const Duration(milliseconds: 200), _tampilkanFokus);
  }

  /// Geser halaman agar judul dan kolom yang sedang diisi terlihat.
  void _tampilkanFokus() {
    if (!mounted || !_muncul || _anim.isAnimating) return;
    final fokus = FocusManager.instance.primaryFocus?.context;
    if (fokus == null || !fokus.mounted) return;
    // Hanya untuk kolom milik halaman ini (bukan dialog/halaman lain)
    if (fokus.findAncestorStateOfType<_LipatKeyboardState>() != this) return;

    final kotak = fokus.findRenderObject();
    final posisi = Scrollable.maybeOf(fokus)?.position;
    if (kotak == null || posisi == null) return;
    final viewport = RenderAbstractViewport.maybeOf(kotak);
    if (viewport == null) return;

    final batasAtas =
        viewport.getOffsetToReveal(kotak, 0).offset - _ruangJudul;
    final batasBawah = viewport.getOffsetToReveal(kotak, 1).offset + 24;

    var tujuan = posisi.pixels;
    if (tujuan < batasBawah) tujuan = batasBawah;
    if (tujuan > batasAtas) tujuan = batasAtas; // judul diutamakan
    tujuan = tujuan.clamp(posisi.minScrollExtent, posisi.maxScrollExtent);

    if ((tujuan - posisi.pixels).abs() > 1) {
      posisi.animateTo(
        tujuan,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_saatFokusPindah);
    _anim.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(LipatKeyboard lama) {
    super.didUpdateWidget(lama);
    _isi = null;
  }

  // Isi halaman tidak dibangun ulang hanya karena keyboard muncul
  @override
  Widget build(BuildContext context) =>
      _isi ??= widget.builder(context, _kendali);
}

/// Melipat isi secara perlahan sambil memudarkannya.
class Lipat extends StatelessWidget {
  const Lipat({super.key, required this.lipat, required this.child});

  final Animation<double> lipat;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: lipat,
      child: child,
      builder: (context, isi) => ClipRect(
        clipBehavior: lipat.value == 0 ? Clip.none : Clip.hardEdge,
        child: Align(
          alignment: Alignment.topLeft,
          heightFactor: 1 - lipat.value,
          child: Opacity(opacity: 1 - lipat.value, child: isi),
        ),
      ),
    );
  }
}

class _FisikaLipat extends ScrollPhysics {
  const _FisikaLipat({
    required this.lipat,
    required this.jarak,
    required this.aktif,
    super.parent,
  });

  final AnimationController lipat;
  final double jarak;
  final bool Function() aktif;

  @override
  _FisikaLipat applyTo(ScrollPhysics? ancestor) => _FisikaLipat(
        lipat: lipat,
        jarak: jarak,
        aktif: aktif,
        parent: buildParent(ancestor),
      );

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) =>
      aktif() || super.shouldAcceptUserOffset(position);

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if (!aktif()) return super.applyPhysicsToUserOffset(position, offset);

    var sisa = offset;
    if (sisa < 0 && lipat.value < 1) {
      final sisaLipat = (1 - lipat.value) * jarak;
      final pakai = -sisa < sisaLipat ? -sisa : sisaLipat;
      lipat.value += pakai / jarak;
      sisa += pakai;
    } else if (sisa > 0 && position.pixels <= 0 && lipat.value > 0) {
      final sisaBuka = lipat.value * jarak;
      final pakai = sisa < sisaBuka ? sisa : sisaBuka;
      lipat.value -= pakai / jarak;
      sisa -= pakai;
    }
    if (sisa == 0) return 0;
    return super.applyPhysicsToUserOffset(position, sisa);
  }
}
