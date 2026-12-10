import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/widgets/app_empty.dart';
import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/theme/app_colors.dart'; // Pastikan AppColors tersedia
import '../providers/permintaan_provider.dart';
import 'permintaan_detail_screen.dart';
import 'permintaan_form_screen.dart';

// State provider lokal khusus untuk memfilter tab status di UI secara dinamis
final statusFilterProvider = StateProvider<String>((ref) => 'Semua');

class PermintaanListScreen extends ConsumerWidget {
  const PermintaanListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permintaanAsync = ref.watch(permintaanProvider);
    final activeFilter = ref.watch(statusFilterProvider);

    // List kategori filter ala tab bar e-commerce
    final List<String> statusTabs = [
      'Semua',
      'Aktif',
      'Terpenuhi',
      'Dibatalkan',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Background abu premium bersih
      appBar: const CustomAppBar(title: 'Permintaan Barang'),
      body: Column(
        children: [
          // 🏷️ SECTION 1: HORIZONTAL FILTER CHIPS BAR (Ala Shopee/Lazada)
          Container(
            height: 60,
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: statusTabs.length,
              itemBuilder: (context, index) {
                final tabName = statusTabs[index];
                final isSelected = activeFilter == tabName;

                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ChoiceChip(
                    label: Text(tabName),
                    selected: isSelected,
                    onSelected: (_) =>
                        ref.read(statusFilterProvider.notifier).state = tabName,
                    selectedColor: AppColors.primary.withValues(alpha: 0.12),
                    backgroundColor: Colors.grey.withValues(alpha: 0.06),
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: isSelected ? AppColors.primary : Colors.black54,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : Colors.transparent,
                    ),
                    showCheckmark: false,
                  ),
                );
              },
            ),
          ),

          // 📦 SECTION 2: LIST PERMINTAAN DENGAN UPGRADED CARDS
          Expanded(
            child: permintaanAsync.when(
              loading: () => const AppLoading(),
              error: (error, stack) => AppError(
                message: error.toString(),
                onRetry: () => ref.invalidate(permintaanProvider),
              ),
              data: (allData) {
                // Filter data berdasarkan tab aktif secara real-time
                final filteredData = activeFilter == 'Semua'
                    ? allData
                    : allData
                          .where(
                            (item) =>
                                item.status.toLowerCase() ==
                                activeFilter.toLowerCase(),
                          )
                          .toList();

                if (filteredData.isEmpty) {
                  return AppEmpty(
                    message: 'Tidak ada permintaan dengan status $activeFilter',
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    ref.invalidate(permintaanProvider);
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: filteredData.length,
                    itemBuilder: (context, index) {
                      final item = filteredData[index];

                      // Hitung rasio pemenuhan barang untuk Progress Bar
                      final double progressRatio = item.jumlah > 0
                          ? (item.jumlahTerpenuhi / item.jumlah).clamp(0.0, 1.0)
                          : 0.0;

                      return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.025),
                                  blurRadius: 15,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PermintaanDetailScreen(
                                          permintaanId: item.id,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Row Atas: Kategori & Badge Status / Prioritas
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.all(
                                                    6,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.primary
                                                        .withValues(
                                                          alpha: 0.06,
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: const Icon(
                                                    Icons.category_rounded,
                                                    size: 14,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  item.kategoriNama ??
                                                      'Kategori Umum',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            _buildPriorityBadge(item.prioritas),
                                          ],
                                        ),
                                        const SizedBox(height: 12),

                                        // Judul Permintaan Utama
                                        Text(
                                          item.judulPermintaan,
                                          style: GoogleFonts.poppins(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),

                                        if (item.deskripsi != null &&
                                            item.deskripsi!.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            item.deskripsi!,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 16),

                                        // E-Commerce Progress Pemenuhan Batang
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Progres Pemenuhan',
                                              style: GoogleFonts.poppins(
                                                fontSize: 11,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            Text(
                                              '${item.jumlahTerpenuhi}/${item.jumlah} Unit',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: LinearProgressIndicator(
                                            value: progressRatio,
                                            minHeight: 8,
                                            backgroundColor: Colors.grey
                                                .withValues(alpha: 0.15),
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                  Color
                                                >(AppColors.primary),
                                          ),
                                        ),
                                        const SizedBox(height: 14),

                                        // Footer Card: Tanggal Input & Status Logistik Akhir
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.calendar_today_rounded,
                                                  size: 12,
                                                  color: Colors.grey[400],
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  item.formattedDate,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    color: Colors.grey[500],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            _buildStatusBadge(item.status),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                          .animate(delay: (index * 80).ms)
                          .fadeIn(duration: 400.ms)
                          .slideY(
                            begin: 0.08,
                            end: 0,
                            curve: Curves.easeOutCubic,
                          );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // ➕ MODERN FLOATING ACTION BUTTON (Dengan Animasi & Glow Tipis)
      floatingActionButton: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PermintaanFormScreen()),
            );
            ref.invalidate(permintaanProvider);
          },
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
          label: Text(
            'Buat Permintaan',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
    );
  }

  // Helper Pembuat Badge Status Logistik
  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'terpenuhi':
        color = Colors.green;
        break;
      case 'diproses':
        color = Colors.blueAccent;
        break;
      case 'menunggu':
      default:
        color = Colors.orange;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // Helper Pembuat Badge Tingkat Urgensi Kebutuhan (Prioritas)
  Widget _buildPriorityBadge(String prioritas) {
    Color color;
    switch (prioritas.toLowerCase()) {
      case 'tinggi':
      case 'mendesak':
        color = Colors.redAccent;
        break;
      case 'sedang':
        color = Colors.orangeAccent;
        break;
      case 'rendah':
      default:
        color = Colors.blueGrey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        prioritas,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
