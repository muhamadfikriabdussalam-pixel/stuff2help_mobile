import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/widgets/app_empty.dart';
import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/theme/app_colors.dart';
// Asumsi authProvider Anda menyediakan data user yang sedang login
// Silakan sesuaikan dengan nama provider autentikasi di proyek Anda
import '../../auth/providers/auth_provider.dart';
import '../providers/distribusi_provider.dart';
import 'distribusi_detail_screen.dart';
import 'distribusi_form_screen.dart';

class DistribusiListScreen extends ConsumerStatefulWidget {
  const DistribusiListScreen({super.key});

  @override
  ConsumerState<DistribusiListScreen> createState() =>
      _DistribusiListScreenState();
}

class _DistribusiListScreenState extends ConsumerState<DistribusiListScreen> {
  String selectedFilter = 'Semua';
  final List<String> filters = [
    'Semua',
    'Menunggu Driver',
    'Driver Ditugaskan',
    'Dalam Penjemputan',
    'Dalam Pengiriman',
    'Menunggu Verifikasi',
    'Selesai',
    'Dibatalkan',
  ];

  @override
  Widget build(BuildContext context) {
    final asyncDistribusi = ref.watch(distribusiListProvider);

    // Membaca state user untuk validasi role Admin
    final authState = ref.watch(authProvider);
    final bool isAdmin = authState.user?.role.toLowerCase() == 'admin';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Pelacakan Distribusi', actions: []),
      body: Column(
        children: [
          // 📦 HORIZONTAL FILTER STATUS (Gaya Logistik Super-App Gojek/Grab)
          Container(
            height: 60,
            width: double.infinity,
            color: Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: filters.length,
              itemBuilder: (context, index) {
                final filterName = filters[index];
                final isSelected = selectedFilter == filterName;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => setState(() => selectedFilter = filterName),
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.grey.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          filterName,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // 🗂️ LIST DATA DISTRIBUSI
          Expanded(
            child: asyncDistribusi.when(
              loading: () => const AppLoading(),
              error: (e, st) => AppError(
                message: e.toString(),
                onRetry: () => ref.invalidate(distribusiListProvider),
              ),
              data: (items) {
                // Proses filter data lokal berdasarkan status yang dipilih
                final filteredItems = items.where((item) {
                  if (selectedFilter == 'Semua') return true;
                  return item.status.toLowerCase() ==
                      selectedFilter.toLowerCase();
                }).toList();

                if (filteredItems.isEmpty) {
                  return AppEmpty(
                    message: selectedFilter == 'Semua'
                        ? 'Belum ada riwayat pengiriman barang'
                        : 'Tidak ada pengiriman berstatus "$selectedFilter"',
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async => ref.invalidate(distribusiListProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return _buildDistributionCard(context, item)
                          .animate()
                          .fadeIn(delay: Duration(milliseconds: index * 50));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // 🔐 PROTECTION: Tombol tambah hanya dirender & bisa diakses oleh ADMIN
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DistribusiFormScreen()),
              ),
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add_road_rounded, color: Colors.white),
              label: Text(
                'Buat Manifes',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ).animate().scale()
          : null,
    );
  }

  // 🏪 KOMPONEN CARD RESI LOGISTIK PREMIUM (JNE/GrabExpress Style)
  Widget _buildDistributionCard(BuildContext context, dynamic item) {
    // Penentuan warna tema badge status logistik secara dinamis
    Color statusColor;
    IconData statusIcon;
    switch (item.status.toLowerCase()) {
      case 'selesai':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'dalam perjalanan':
        statusColor = Colors.orange;
        statusIcon = Icons.local_shipping_rounded;
        break;
      default:
        statusColor = Colors.blue;
        statusIcon = Icons.pending_actions_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DistribusiDetailScreen(distribusiId: item.id),
          ),
        ),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card: Manifest ID & Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.qr_code_2_rounded,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'REQ-${item.permintaanId} / #DST-${item.id}',
                        style: GoogleFonts.spaceMono(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 12, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          item.status,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: Color(0xFFE9ECEF),
                ),
              ),

              // Detail Konten Ekspedisi
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                    child: const Icon(
                      Icons.inventory_2_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.namaBarang,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Kebutuhan: ${item.judulPermintaan}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Informasi Driver & Kuantitas Muatan
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Kurir: ${item.namaDriver}',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F3F5),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${item.jumlahDisalurkan} Unit',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Align(
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: Colors.black26,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
