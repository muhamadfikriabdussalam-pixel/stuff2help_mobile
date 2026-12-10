import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/permintaan_provider.dart';
import 'edit_permintaan_screen.dart';

class PermintaanDetailScreen extends ConsumerWidget {
  final int permintaanId;

  const PermintaanDetailScreen({super.key, required this.permintaanId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(permintaanDetailProvider(permintaanId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Detail Kebutuhan'),
      body: detailAsync.when(
        loading: () => const AppLoading(),
        error: (error, stack) => AppError(
          message: error.toString(),
          onRetry: () => ref.invalidate(permintaanDetailProvider(permintaanId)),
        ),
        data: (permintaan) {
          // Menghitung persentase progres pemenuhan logistik
          final double progressPercent = permintaan.jumlah > 0
              ? (permintaan.jumlahTerpenuhi / permintaan.jumlah).clamp(0.0, 1.0)
              : 0.0;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 💳 SECTION 1: MAIN SUMMARY CARD (DENGAN PROGRESS PERSENTASE)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 15,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildBadgePrioritas(permintaan.prioritas),
                                  const SizedBox(height: 10),
                                  Text(
                                    permintaan.judulPermintaan,
                                    style: GoogleFonts.poppins(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Dibuat pada ${permintaan.formattedDate}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Indikator Progress Donasi Melingkar Premium
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: CircularProgressIndicator(
                                    value: progressPercent,
                                    strokeWidth: 6,
                                    backgroundColor: Colors.grey.withValues(
                                      alpha: 0.12,
                                    ),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          AppColors.primary,
                                        ),
                                  ),
                                ),
                                Text(
                                  '${(progressPercent * 100).toInt()}%',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ).animate().fadeIn().slideY(begin: 0.05, end: 0),
                      const SizedBox(height: 20),

                      // 🗺️ SECTION 2: VISUAL TRACKING TIMELINE
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status Alur Distribusi',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildTimelineStep(
                                  'Aktif',
                                  permintaan.status,
                                  permintaan.jumlahTerpenuhi,
                                  isFirst: true,
                                ),
                                _buildTimelineStep(
                                  'Diproses',
                                  permintaan.status,
                                  permintaan.jumlahTerpenuhi,
                                ),
                                _buildTimelineStep(
                                  'Terpenuhi',
                                  permintaan.status,
                                  permintaan.jumlahTerpenuhi,
                                  isLast: true,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 100.ms),
                      const SizedBox(height: 20),

                      // 📊 SECTION 3: METADATA GRID DETAILS
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        childAspectRatio: 2.3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        children: [
                          _buildGridInfoTile(
                            'Target Total',
                            '${permintaan.jumlah} Unit',
                            Icons.inventory_2_rounded,
                            Colors.blue,
                          ),
                          _buildGridInfoTile(
                            'Telah Terpenuhi',
                            '${permintaan.jumlahTerpenuhi} Unit',
                            Icons.task_alt_rounded,
                            Colors.green,
                          ),
                          _buildGridInfoTile(
                            'Kategori',
                            permintaan.kategoriNama ?? 'Umum',
                            Icons.category_rounded,
                            Colors.purple,
                          ),
                          _buildGridInfoTile(
                            'Nama Penerima',
                            permintaan.penerimaNama ?? 'Anonim',
                            Icons.person_rounded,
                            Colors.orange,
                          ),
                        ],
                      ).animate().fadeIn(delay: 150.ms),
                      const SizedBox(height: 20),

                      // 📝 SECTION 4: DESKRIPSI KEBUTUHAN
                      if (permintaan.deskripsi != null &&
                          permintaan.deskripsi!.isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Keterangan Kebutuhan',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                permintaan.deskripsi!,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 200.ms),
                    ],
                  ),
                ),
              ),

              // 🎛️ SECTION 5: PREMIUM BOTTOM ACTIONS BAR (Thumb-friendly UX)
              Container(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  MediaQuery.of(context).padding.bottom + 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 20,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Tombol Hapus (Varian Outline Minimalis)
                    IconButton.filledTonal(
                      onPressed: () => _handleDelete(
                        context,
                        ref,
                        permintaan.id,
                        permintaan.judulPermintaan,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red.withValues(alpha: 0.08),
                        foregroundColor: Colors.redAccent,
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 24),
                    ),
                    const SizedBox(width: 14),
                    // Tombol Edit Utama (Lebar Dominan)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditPermintaanScreen(permintaan: permintaan),
                            ),
                          );
                          ref.invalidate(
                            permintaanDetailProvider(permintaan.id),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(
                          Icons.mode_edit_outline_rounded,
                          size: 20,
                        ),
                        label: Text(
                          'Ubah Rincian Data',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 250.ms),
            ],
          );
        },
      ),
    );
  }

  // Helper Pembuat Komponen Grid Info Item
  Widget _buildGridInfoTile(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper Pembuat Langkah Alur Timeline Pelacakan Paket
  Widget _buildTimelineStep(
    String stepName,
    String currentStatus,
    int jumlahTerpenuhi, {
    bool isFirst = false,
    bool isLast = false,
  }) {
    final normalized = currentStatus.toLowerCase();
    final String effectiveStatus;
    if (normalized == 'terpenuhi') {
      effectiveStatus = 'terpenuhi';
    } else if (normalized == 'aktif' && jumlahTerpenuhi > 0) {
      effectiveStatus = 'diproses';
    } else if (normalized == 'aktif') {
      effectiveStatus = 'aktif';
    } else {
      effectiveStatus = '';
    }

    final statusOrder = ['aktif', 'diproses', 'terpenuhi'];
    final int currentIdx = statusOrder.indexOf(effectiveStatus);
    final int stepIdx = statusOrder.indexOf(stepName.toLowerCase());

    final bool isCompleted = currentIdx >= 0 && currentIdx >= stepIdx;
    final bool isActive = currentIdx >= 0 && currentIdx == stepIdx;

    final Color stateColor = isActive
        ? AppColors.primary
        : (isCompleted
              ? AppColors.primary.withValues(alpha: 0.6)
              : Colors.grey[300]!);

    return Expanded(
      child: Row(
        children: [
          if (!isFirst)
            Expanded(
              child: Divider(
                color: isCompleted ? AppColors.primary : Colors.grey[200],
                thickness: 2,
              ),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : Colors.transparent,
                ),
                child: CircleAvatar(
                  radius: isActive ? 10 : 8,
                  backgroundColor: stateColor,
                  child: isCompleted && !isActive
                      ? const Icon(Icons.check, size: 10, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                stepName,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (!isLast)
            Expanded(
              child: Divider(
                color: currentIdx > stepIdx
                    ? AppColors.primary
                    : Colors.grey[200],
                thickness: 2,
              ),
            ),
        ],
      ),
    );
  }

  // Helper Pembuat Badge Prioritas Urgensi Kebutuhan
  Widget _buildBadgePrioritas(String prioritas) {
    Color color = prioritas.toLowerCase() == 'tinggi'
        ? Colors.redAccent
        : (prioritas.toLowerCase() == 'sedang'
              ? Colors.orange
              : Colors.blueGrey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$prioritas URGENT',
        style: GoogleFonts.poppins(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // Fungsi Logika Konfirmasi Dialog & Penghapusan Data Terpusat
  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    int id,
    String judul,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Permintaan',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus pengajuan "$judul"? Tindakan ini tidak dapat dibatalkan.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Hapus Permanen',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final repo = ref.read(permintaanRepositoryProvider);
      await repo.deletePermintaan(id);
      ref.invalidate(permintaanProvider);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permintaan berhasil dihapus'),
          backgroundColor: Colors.black87,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
}
