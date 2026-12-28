part of '../dashboard/unified_dashboard.dart';

class LiveCameraCapturePage extends StatefulWidget {
  const LiveCameraCapturePage({super.key});

  @override
  State<LiveCameraCapturePage> createState() => _LiveCameraCapturePageState();
}

class _LiveCameraCapturePageState extends State<LiveCameraCapturePage> {
  CameraController? _controller;
  bool _isReady = false;
  bool _isTaking = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() => _errorMsg = 'Tidak ada kamera yang terdeteksi.');
        return;
      }

      // Utamakan kamera belakang di HP; jika tidak ada (di laptop/web), pakai yang tersedia
      final selectedCam = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final ctrl = CameraController(
        selectedCam,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await ctrl.initialize();
      if (!mounted) return;
      setState(() {
        _controller = ctrl;
        _isReady = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = 'Gagal memuat kamera: $e');
    }
  }

  Future<void> _takePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized || _isTaking) {
      return;
    }
    setState(() => _isTaking = true);
    try {
      final XFile file = await _controller!.takePicture();
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;
      Navigator.pop(context, bytes);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isTaking = false);
      TopToast.gagal(context, 'Gagal memotret: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox(
        width: size.width,
        height: size.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. PREVIEW KAMERA FULL LAYAR
            if (_errorMsg != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _errorMsg!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ),
              )
            else if (!_isReady || _controller == null)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            else
              SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller!.value.previewSize?.height ?? size.width,
                    height:
                        _controller!.value.previewSize?.width ?? size.height,
                    child: CameraPreview(_controller!),
                  ),
                ),
              ),

            // 2. TOMBOL KEMBALI DI POJOK KIRI ATAS
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              child: InkWell(
                onTap: () => Navigator.pop(context, null),
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.55),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),

            // 3. TOMBOL SHUTTER (POTRET) DI TENGAH BAWAH
            if (_isReady)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 42,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _takePhoto,
                    child: Container(
                      width: 78,
                      height: 78,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isTaking ? Colors.grey : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
