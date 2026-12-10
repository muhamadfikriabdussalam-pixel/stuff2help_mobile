// lib/features/dashboard/screens/panduan_penerima_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class PanduanPenerimaScreen extends StatelessWidget {
  const PanduanPenerimaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Panduan Penerima',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildStep(
            number: '1',
            title: 'Ajukan Permintaan Bantuan',
            desc:
                'Gunakan fitur "Buat Permintaan" pada dashboard untuk mulai menulis barang kebutuhan yang kamu perlukan.',
          ),
          _buildStep(
            number: '2',
            title: 'Tunggu Proses Pencocokan',
            desc:
                'Sistem akan mencocokkan permintaan kamu dengan donasi yang tersedia dari para donatur.',
          ),
          _buildStep(
            number: '3',
            title: 'Pantau Distribusi',
            desc:
                'Jika status telah berubah, kamu dapat melacak pengiriman barang secara langsung melalui menu Tracking Distribusi.',
          ),
        ],
      ),
    );
  }

  Widget _buildStep({
    required String number,
    required String title,
    required String desc,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              child: Text(
                number,
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
