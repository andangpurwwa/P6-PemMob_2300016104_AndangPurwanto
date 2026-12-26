import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _handled = false;
  bool _torchOn = false; // cuma buat ganti ikon senter

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null) {
        _handled = true;
        Navigator.pop(context, value); // kirim hasil ke halaman sebelumnya
        return;
      }
    }
  }

  Future<void> _toggleTorch() async {
    await _controller.toggleTorch();
    if (!mounted) return;
    setState(() => _torchOn = !_torchOn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Produk'),
        actions: [
          IconButton(
            tooltip: 'Senter',
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleTorch,
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          // Overlay gelap dengan lubang bidik di tengah
          CustomPaint(
            size: Size.infinite,
            painter: _ScannerOverlayPainter(
              borderColor: Theme.of(context).colorScheme.primary,
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Transform.translate(
              offset: const Offset(0, 165),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Arahkan kamera ke QR Code produk',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  final Color borderColor;

  const _ScannerOverlayPainter({required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    const double frameSize = 250;
    const double radius = 16;
    const double cornerLength = 28;
    const double strokeWidth = 4;

    final frameRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: frameSize,
      height: frameSize,
    );
    final frameRRect =
        RRect.fromRectAndRadius(frameRect, const Radius.circular(radius));

    // Latar gelap transparan di luar area bidik
    final overlayPath = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(frameRRect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      overlayPath,
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );

    // Garis tepi tipis di sekeliling kotak
    canvas.drawRRect(
      frameRRect,
      Paint()
        ..color = Colors.white54
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Aksen sudut di keempat pojok kotak bidik
    final cornerPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final double l = frameRect.left;
    final double t = frameRect.top;
    final double r = frameRect.right;
    final double b = frameRect.bottom;

    final corners = Path()
      // Kiri atas
      ..moveTo(l, t + cornerLength)
      ..lineTo(l, t + radius)
      ..quadraticBezierTo(l, t, l + radius, t)
      ..lineTo(l + cornerLength, t)
      // Kanan atas
      ..moveTo(r - cornerLength, t)
      ..lineTo(r - radius, t)
      ..quadraticBezierTo(r, t, r, t + radius)
      ..lineTo(r, t + cornerLength)
      // Kanan bawah
      ..moveTo(r, b - cornerLength)
      ..lineTo(r, b - radius)
      ..quadraticBezierTo(r, b, r - radius, b)
      ..lineTo(r - cornerLength, b)
      // Kiri bawah
      ..moveTo(l + cornerLength, b)
      ..lineTo(l + radius, b)
      ..quadraticBezierTo(l, b, l, b - radius)
      ..lineTo(l, b - cornerLength);

    canvas.drawPath(corners, cornerPaint);
  }

  @override
  bool shouldRepaint(covariant _ScannerOverlayPainter oldDelegate) =>
      oldDelegate.borderColor != borderColor;
}
