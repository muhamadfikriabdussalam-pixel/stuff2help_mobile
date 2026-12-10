import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class AdminGuidelineScreen extends StatelessWidget {
  const AdminGuidelineScreen({super.key});

  Widget _buildGuidelineCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9ECEF), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 24),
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
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Panduan Operasional Admin',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hak Akses & Kewenangan',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sebagai administrator, Anda memegang kendali penuh atas manajemen rantai pasok distribusi bantuan berikut:',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            _buildGuidelineCard(
              icon: Icons.auto_awesome_rounded,
              iconColor: AppColors.primary,
              title: 'Algoritma Generate Matching',
              description:
                  'Menghubungkan ketersediaan barang donasi yang masuk dari Donatur dengan daftar ajuan kebutuhan dari Penerima secara otomatis via Floating Action Button.',
            ),
            _buildGuidelineCard(
              icon: Icons.local_shipping_rounded,
              iconColor: Colors.teal,
              title: 'Manajemen Driver & Distribusi',
              description:
                  'Memantau kesiapan armada kurir (Driver), memetakan manifes jalan, serta memvalidasi tanggal pickup hingga estimasi paket sampai di lokasi tujuan.',
            ),
            _buildGuidelineCard(
              icon: Icons.picture_as_pdf_rounded,
              iconColor: Colors.redAccent,
              title: 'Rekapitulasi & Audit Laporan',
              description:
                  'Mengekspor seluruh riwayat aktivitas logistik platform ke dalam dokumen berformat PDF yang sah untuk keperluan pelaporan berkala.',
            ),
            _buildGuidelineCard(
              icon: Icons.verified_user_rounded,
              iconColor: Colors.blueAccent,
              title: 'Verifikasi Akun (Dalam Pengembangan)',
              description:
                  'Fungsi filter keamanan untuk meninjau berkas legalitas pengguna baru sebelum diberikan akses penuh ke dalam platform.',
            ),
          ],
        ),
      ),
    );
  }
}
