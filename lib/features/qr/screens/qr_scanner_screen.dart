import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../distribusi/providers/distribusi_provider.dart';
import '../../tracking/providers/tracking_provider.dart';

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    formats: [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.normal,
  );
  bool _isProcessing = false;
  bool _isTorchOn = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    if (capture.barcodes.isEmpty) return;

    final barcode = capture.barcodes.first;
    final qrToken = barcode.rawValue;

    if (qrToken == null || qrToken.trim().isEmpty) return;

    setState(() => _isProcessing = true);
    _controller
        .stop(); // Hentikan scanner segera setelah terdeteksi agar tidak multi-trigger

    try {
      final response = await DioClient.dio.post(
        '/qr/verify',
        data: {'qr_token': qrToken},
      );

      if (!mounted) return;

      if (response.data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'QR berhasil diverifikasi! Distribusi selesai.',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF2E7D32),
          ),
        );
        ref.invalidate(distribusiListProvider);
        ref.invalidate(driverDistribusiProvider);
        ref.invalidate(penerimaDashboardProvider);
        Navigator.pop(context);
        return; // Keluar agar tidak memicu block start() di bawah
      } else {
        _showErrorSnackBar(response.data['message'] ?? 'Gagal verifikasi');
      }
    } catch (e) {
      if (!mounted) return;
      String errMsg = 'Terjadi kesalahan sistem';
      if (e is DioException) {
        errMsg = e.response?.data['message'] ?? e.message ?? errMsg;
      } else {
        errMsg = e.toString();
      }
      _showErrorSnackBar(errMsg);
    }

    // Jika sampai di sini, berarti verifikasi gagal. Nyalakan kembali scanner secara aman.
    if (mounted) {
      setState(() => _isProcessing = false);
      Future.delayed(const Duration(seconds: 1), () async {
        if (mounted) {
          try {
            await _controller.start();
          } catch (_) {}
        }
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: const CustomAppBar(title: 'Scan QR Verifikasi'),
      body: Stack(
        children: [
          // 🎥 1. CAMERA FEED SCREEN
          MobileScanner(controller: _controller, onDetect: _onDetect),

          // 🔳 2. DESIGN SCANNER OVERLAY (MODERN VIEWPORT)
          ColorFiltered(
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(
                alpha: 0.65,
              ), // Tingkat kegelapan luar frame
              BlendMode.srcOut,
            ),
            child: Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.transparent,
                    backgroundBlendMode: BlendMode.dstOut,
                  ),
                ),
                Center(
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 🟢 3. INDIKATOR BORDER BOX JELAS
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 3),
                borderRadius: BorderRadius.circular(24),
              ),
              child: _isProcessing
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.green),
                    )
                  : const SizedBox.shrink(),
            ),
          ),

          // 📲 4. PANEL KONTROL & INSTRUKSI UX (FLOATING AT BOTTOM)
          Positioned(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).padding.bottom + 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Arahkan kamera ke QR Code yang tertera pada device Driver untuk merampungkan proses distribusi',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.9),
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 🎛️ ROW TOMBOL AKSI: SENTER & TUKAR KAMERA
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Tombol Senter
                    IconButton.filledTonal(
                      onPressed: () async {
                        await _controller.toggleTorch();
                        setState(() {
                          _isTorchOn = !_isTorchOn;
                        });
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: _isTorchOn
                            ? Colors.amber
                            : Colors.white24,
                        foregroundColor: _isTorchOn
                            ? Colors.black
                            : Colors.white,
                        padding: const EdgeInsets.all(16),
                        shape: const CircleBorder(),
                      ),
                      icon: Icon(
                        _isTorchOn
                            ? Icons.flash_on_rounded
                            : Icons.flash_off_rounded,
                      ),
                    ),
                    const SizedBox(width: 20), // Jarak antar tombol
                    // 🔄 TOMBOL BARU: TUKAR KAMERA (DEPAN <-> BELAKANG)
                    IconButton.filledTonal(
                      onPressed: () async {
                        await _controller.switchCamera();
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white24,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                        shape: const CircleBorder(),
                      ),
                      icon: const Icon(Icons.flip_camera_ios_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
