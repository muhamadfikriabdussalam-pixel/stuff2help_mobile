import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/dashboard_provider.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';

class DashboardPenerimaScreen extends ConsumerWidget {
  const DashboardPenerimaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(penerimaDashboardProvider);
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return dashboard.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('$e')),
      data: (data) {
        // Mapping data statistik sesuai dengan kebutuhan Penerima
        final totalPermintaan = data['total_permintaan'] ?? 0;
        final permintaanTerpenuhi =
            data['permintaan_terpenuhi'] ?? data['permintaan_selesai'] ?? 0;
        final riwayatDistribusi =
            data['riwayat_distribusi'] ?? data['total_distribusi'] ?? 0;
        final barangDiterima =
            data['total_barang_diterima'] ??
            data['barang_diterima'] ??
            data['total_diterima'] ??
            0;

        // Mengambil list riwayat distribusi selesai dari JSON (jika ada)
        final List listRiwayatSelesai =
            (data['distribusi_selesai'] ?? data['riwayat_list'] ?? []) as List;

        return RefreshIndicator(
          onRefresh: () => ref.refresh(penerimaDashboardProvider.future),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // 🟢 SECTION 1: HEADER GRADIENT PREMIUM (DENGAN PROFIL & MATTE CARD)
              Stack(
                children: [
                  // Background Gradient Melengkung Mewah
                  Container(
                    height: 250,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, Color(0xFF0D3210)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(36),
                        bottomRight: Radius.circular(36),
                      ),
                    ),
                  ),

                  // Ornamen Lingkaran Abstrak Transparan
                  Positioned(
                    top: -40,
                    right: -40,
                    child: CircleAvatar(
                      radius: 100,
                      backgroundColor: Colors.white.withValues(alpha: 0.04),
                    ),
                  ),
                  Positioned(
                    top: 60,
                    left: -50,
                    child: CircleAvatar(
                      radius: 70,
                      backgroundColor: Colors.white.withValues(alpha: 0.03),
                    ),
                  ),

                  // Konten Header Utama (AppBar - Title & Notifikasi)
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Bar Profil Pengguna & Judul Dashboard Penerima
                          Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white24,
                                    width: 2,
                                  ),
                                ),
                                child: UserAvatar(
                                  radius: 24,
                                  fotoUrl: user?.fotoProfil,
                                  name: user?.nama ?? 'Penerima',
                                  backgroundColor: Colors.white24,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Dashboard Penerima',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      user?.nama ?? 'Pengguna',
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Tombol Notifikasi Bersih Modern
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  onPressed: () =>
                                      context.push('/notifications'),
                                  icon: const Icon(
                                    Icons.notifications_none_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Card Status Ringkasan Utama (Glassmorphism Matte Effect)
                          Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.1,
                                      ),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'TOTAL BARANG DITERIMA',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: Colors.white60,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(
                                          '$barangDiterima',
                                          style: GoogleFonts.poppins(
                                            fontSize: 38,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Barang Sukses',
                                          style: GoogleFonts.poppins(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Kamu memiliki $totalPermintaan permintaan aktif dalam sistem bantuan.',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.white.withValues(
                                          alpha: 0.8,
                                        ),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              .animate()
                              .fadeIn(duration: 500.ms)
                              .slideY(
                                begin: 0.1,
                                end: 0,
                                curve: Curves.easeOutCubic,
                              ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // 💳 1. PENGGANTI SEKSYEN POIN: CARD PENYEMANGAT & AJAKAN PENERIMA
              Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.volunteer_activism_rounded,
                              color: AppColors.primary,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Barang Apa yang Anda Butuhkan?',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Setiap permintaan yang anda inginkan, akan kami penuhi.',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => context.push('/panduan-penerima'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary.withValues(
                                alpha: 0.08,
                              ),
                              shadowColor: Colors.transparent,
                              foregroundColor: AppColors.primary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Info',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 150.ms)
                  .scale(begin: const Offset(0.98, 0.98)),

              // 📦 SECTION 2: GRID STATISTIK AKTIVITAS (4 STAT CARD)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Aktivitas',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.4,
                      children: [
                        StatCard(
                          title: 'Total Permintaan',
                          value: '$totalPermintaan',
                          icon: Icons.assignment_returned_rounded,
                          iconColor: AppColors.primary,
                        ),
                        StatCard(
                          title: 'Permintaan Terpenuhi',
                          value: '$permintaanTerpenuhi',
                          icon: Icons.assignment_turned_in_rounded,
                          iconColor: Colors.green,
                        ),
                        StatCard(
                          title: 'Riwayat Distribusi',
                          value: '$riwayatDistribusi',
                          icon: Icons.history_rounded,
                          iconColor: Colors.orange,
                        ),
                        StatCard(
                          title: 'Barang Diterima',
                          value: '$barangDiterima',
                          icon: Icons.inventory_2_rounded,
                          iconColor: Colors.blueAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 250.ms),

              // ⚡ SECTION 3: AKSI CEPAT (3 BUTTON UTAMA)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aksi Cepat',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        // 1. Buat Permintaan Baru
                        _buildQuickActionButton(
                          context,
                          title: 'Buat Permintaan',
                          icon: Icons.add_circle_outline_rounded,
                          color: AppColors.primary,
                          route: '/permintaan-form',
                        ),
                        // 2. Lihat Distribusi
                        _buildQuickActionButton(
                          context,
                          title: 'Lihat Distribusi',
                          icon: Icons.local_post_office_rounded,
                          color: Colors.orange,
                          route: '/distribusi',
                        ),
                        // 3. Lacak / Tracking Distribusi
                        _buildQuickActionButton(
                          context,
                          title: 'Tracking Distribusi',
                          icon: Icons.local_shipping_rounded,
                          color: Colors.blue,
                          route: '/distribusi',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 🎟️ 2. PENGGANTI BENEFIT & REWARD: LIST RIWAYAT DISTRIBUSI SELESAI
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riwayat Distribusi Selesai',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (listRiwayatSelesai.isEmpty)
                      // Tampilan Fallback Placeholder Menarik jika data list masih kosong
                      _buildMenuRow(
                        context,
                        title: 'Belum Ada Riwayat Distribusi',
                        subtitle:
                            'Distribusi barang selesai akan muncul di sini.',
                        icon: Icons.task_alt_rounded,
                        color: Colors.green,
                        route: '/distribusi',
                      )
                    else
                      // Render list dinamis jika data tersedia dari provider
                      ...listRiwayatSelesai.map((item) {
                        final namaBarang =
                            item['barang']?['nama_barang'] ??
                            item['nama_barang'] ??
                            'Bantuan Terdistribusi';
                        final jumlah = item['jumlah_disalurkan'] ?? 0;
                        final tanggalRaw =
                            (item['qr_verified_at'] ??
                                    item['updated_at'] ??
                                    item['tanggal'])
                                ?.toString();
                        final tanggal = tanggalRaw != null && tanggalRaw.length >= 10
                            ? tanggalRaw.substring(0, 10)
                            : '-';
                        return _buildMenuRow(
                          context,
                          title: '$namaBarang ($jumlah unit)',
                          subtitle: 'Selesai pada: $tanggal',
                          icon: Icons.check_circle_rounded,
                          color: Colors.green,
                          route: '/distribusi',
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Helper Widget: Tombol Grid Aksi Cepat FinTech Style
  Widget _buildQuickActionButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push(route),
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),
    );
  }

  // Helper Widget: Baris List Riwayat Modern Premium
  Widget _buildMenuRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(route),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: Colors.grey.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 450.ms).slideX(begin: 0.04, end: 0);
  }
}
