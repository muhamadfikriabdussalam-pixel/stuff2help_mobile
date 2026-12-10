import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/url_helper.dart';
import '../../auth/providers/auth_provider.dart';
import '../../bukti/providers/bukti_provider.dart';
import '../../bukti/screens/upload_bukti_screen.dart';
import '../../qr/screens/qr_scanner_screen.dart';
import '../../rating/providers/rating_provider.dart';
import '../../rating/screens/rating_form_screen.dart';
import '../../tracking/screens/tracking_detail_screen.dart';
import '../providers/distribusi_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';

class DistribusiDetailScreen extends ConsumerWidget {
  final int distribusiId;
  const DistribusiDetailScreen({super.key, required this.distribusiId});

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
        return const Color(0xFF2E7D32); // Hijau
      case 'dalam pengiriman':
      case 'dalam perjalanan':
        return const Color(0xFFEF6C00); // Oranye
      case 'dibatalkan':
        return Colors.redAccent;
      default:
        return const Color(0xFF1565C0); // Biru
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(distribusiDetailProvider(distribusiId));
    final authState = ref.watch(authProvider);

    if (authState.user == null && !authState.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(authProvider.notifier).loadUser();
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Detail Pengiriman'),
      body: async.when(
        loading: () => const AppLoading(),
        error: (e, st) => AppError(
          message: e.toString(),
          onRetry: () => ref.invalidate(distribusiDetailProvider(distribusiId)),
        ),
        data: (item) {
          final user = authState.user;
          final isAdmin = user?.role == 'Admin';
          final isDriver = user?.role == 'Driver';
          final isPenerima = user?.role == 'Penerima';

          final ratingAsync = ref.watch(ratingByDistribusiProvider(item.id));
          final buktiAsync = ref.watch(buktiByDistribusiProvider(item.id));
          final statusColor = _getStatusColor(item.status);

          // Ambil data rating secara aman jika statusnya AsyncData
          final currentRating = ratingAsync.valueOrNull;
          final currentBukti = buktiAsync.valueOrNull;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 💳 SECTION 1: RESI HEADER CARD
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Nomor Resi / Manifes',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: Colors.grey[400],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '#DST-${item.id}',
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                item.status.toUpperCase(),
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn().slideY(begin: 0.05, end: 0),
                      const SizedBox(height: 20),

                      // 📸 SECTION 2: QR CODE GENERATOR (KHUSUS DRIVER)
                      if (item.qrToken != null &&
                          isDriver &&
                          item.status == 'Menunggu Verifikasi') ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.qr_code_2_rounded,
                                    color: Colors.green,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'QR Code Verifikasi Tersedia',
                                    style: GoogleFonts.poppins(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Center(
                                child: QrImageView(
                                  data: item.qrToken!,
                                  version: QrVersions.auto,
                                  size: 160,
                                  gapless: false,
                                  eyeStyle: const QrEyeStyle(
                                    eyeShape: QrEyeShape.square,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 100.ms),
                        const SizedBox(height: 20),
                      ],

                      // 📦 SECTION 3: INFORMASI DETAIL MANIFEST LOGISTIK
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
                              'Informasi Logistik',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildInfoRow(
                              Icons.inventory_2_rounded,
                              'Nama Item / Barang',
                              item.namaBarang,
                            ),
                            _buildInfoRow(
                              Icons.assignment_turned_in_rounded,
                              'Judul Kebutuhan',
                              item.judulPermintaan,
                            ),
                            _buildInfoRow(
                              Icons.tag_rounded,
                              'Jumlah Kuantitas',
                              '${item.jumlahDisalurkan} Unit',
                            ),
                            _buildInfoRow(
                              Icons.departure_board_rounded,
                              'Tanggal Pickup',
                              item.tanggalPickup,
                            ),
                            _buildInfoRow(
                              Icons.local_shipping_rounded,
                              'Tanggal Estimasi Pengiriman',
                              item.tanggalPengiriman,
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 120.ms),
                      const SizedBox(height: 20),

                      // 👥 SECTION 4: INFORMASI STAKEHOLDER / PETUGAS LAPANGAN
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
                              'Petugas Lapangan',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildInfoRow(
                              Icons.delivery_dining_rounded,
                              'Kurir Pengantar (Driver)',
                              item.namaDriver,
                            ),
                            _buildInfoRow(
                              Icons.admin_panel_settings_rounded,
                              'Dispatcher Penanggung Jawab (Admin)',
                              item.namaAdmin,
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 150.ms),
                      const SizedBox(height: 20),

                      // 📊 SECTION 5: RATING PENERIMA (Hanya muncul jika sudah memberi rating)
                      if (currentRating != null) ...[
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
                                'Rating & Ulasan Penerima',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  // Generasi komponen bintang interaktif
                                  ...List.generate(5, (index) {
                                    final starValue = index + 1;
                                    final isFilled =
                                        starValue <=
                                        currentRating.rating.round();
                                    return Icon(
                                      isFilled
                                          ? Icons.star_rounded
                                          : Icons.star_border_rounded,
                                      color: Colors.amber,
                                      size: 26,
                                    );
                                  }),
                                  const SizedBox(width: 8),
                                  Text(
                                    '(${currentRating.rating.toStringAsFixed(1)} / 5.0)',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              if (currentRating.ulasan != null &&
                                  currentRating.ulasan!.trim().isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8F9FA),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFFE9ECEF),
                                    ),
                                  ),
                                  child: Text(
                                    '"${currentRating.ulasan!}"',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ).animate().fadeIn(delay: 170.ms),
                        const SizedBox(height: 20),
                      ],

                      // 📷 SECTION 5B: BUKTI PENGIRIMAN (Jika sudah diunggah driver)
                      if (currentBukti != null) ...[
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
                                'Bukti Serah Terima',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (UrlHelper.resolveImageUrl(
                                    currentBukti.fotoUrl,
                                  ) !=
                                  null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.network(
                                    UrlHelper.resolveImageUrl(
                                      currentBukti.fotoUrl,
                                    )!,
                                    height: 180,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      height: 100,
                                      color: Colors.grey.shade100,
                                      alignment: Alignment.center,
                                      child: const Text('Foto bukti gagal dimuat'),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                Icons.person_outline_rounded,
                                'Diterima Oleh',
                                currentBukti.namaPenerima,
                              ),
                              _buildInfoRow(
                                Icons.access_time_rounded,
                                'Waktu Serah Terima',
                                currentBukti.waktuSerahTerima
                                    .toLocal()
                                    .toString()
                                    .substring(0, 16),
                              ),
                              if (currentBukti.catatan != null &&
                                  currentBukti.catatan!.isNotEmpty)
                                _buildInfoRow(
                                  Icons.note_alt_outlined,
                                  'Catatan Serah Terima',
                                  currentBukti.catatan!,
                                ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 170.ms),
                        const SizedBox(height: 20),
                      ],

                      // 📝 SECTION 6: CATATAN EKSPEDISI
                      if (item.catatan != null && item.catatan!.isNotEmpty) ...[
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
                                'Catatan Tambahan Pengiriman',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                item.catatan!,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 180.ms),
                        const SizedBox(height: 20),
                      ],

                      // 🚚 SECTION 7: POSISI BUTTON LIVE TRACKING
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TrackingDetailScreen(distribusiId: item.id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.map_rounded, size: 18),
                        label: Text(
                          'Lacak Distribusi Paket',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ).animate().fadeIn(delay: 200.ms),
                    ],
                  ),
                ),
              ),

              // 🎛️ SECTION 8: FLOATING BOTTOM ACTION BAR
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // A. TOMBOL UPLOAD BUKTI (KHUSUS DRIVER & STATUS AKTIF)
                    if (isDriver && item.status == 'Dalam Pengiriman')
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UploadBuktiScreen(
                                distribusiId: item.id,
                                initialNamaPenerima: '',
                              ),
                            ),
                          ).then((_) {
                            ref.invalidate(distribusiDetailProvider(item.id));
                            ref.invalidate(buktiByDistribusiProvider(item.id));
                            ref.invalidate(distribusiListProvider);
                          });
                        },
                        icon: const Icon(Icons.upload_file_rounded),
                        label: Text(
                          'Upload Bukti Pengiriman',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                      ),

                    // B. TOMBOL SCAN QR VERIFIKASI (KHUSUS PENERIMA)
                    if (isPenerima &&
                        item.status == 'Menunggu Verifikasi') ...[
                      OutlinedButton.icon(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QrScannerScreen(),
                            ),
                          );
                          ref.invalidate(distribusiDetailProvider(item.id));
                          ref.invalidate(penerimaDashboardProvider);
                        },
                        icon: const Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 18,
                        ),
                        label: Text(
                          'Scan QR Verifikasi',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Colors.green,
                            width: 1.5,
                          ),
                          foregroundColor: Colors.green,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // C. TOMBOL AJUKAN RATING DRIVER (Hanya muncul jika belum ada rating sama sekali)
                    if (isPenerima &&
                        item.status == 'Selesai' &&
                        currentRating == null)
                      ratingAsync.when(
                        data: (rating) {
                          if (rating != null) return const SizedBox.shrink();
                          return ElevatedButton.icon(
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RatingFormScreen(distribusiId: item.id),
                                ),
                              );
                              ref.invalidate(
                                ratingByDistribusiProvider(item.id),
                              );
                              ref.invalidate(distribusiDetailProvider(item.id));
                              ref.invalidate(penerimaDashboardProvider);
                            },
                            icon: const Icon(Icons.star_rate_rounded),
                            label: Text(
                              'Beri Rating Layanan Driver',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, _) => const SizedBox.shrink(),
                      ),

                    // D. MANAGEMENT HUB EDIT & DELETE ACTIONS (KHUSUS ADMIN)
                    if (isAdmin &&
                        item.status != 'Selesai' &&
                        item.status != 'Dibatalkan')
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _showEditStatusDialog(context, ref, item),
                              icon: const Icon(Icons.edit_road_rounded),
                              label: Text(
                                'Ubah Status',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                                foregroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton.filledTonal(
                            onPressed: () =>
                                _handleDeleteDistribusi(context, ref, item.id),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.red.withValues(
                                alpha: 0.08,
                              ),
                              foregroundColor: Colors.redAccent,
                              padding: const EdgeInsets.all(14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      )
                    else ...[
                      // Warning info jika data status sudah masuk status final
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              size: 18,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Manifes distribusi ini sudah bersifat final (Selesai/Dibatalkan) dan tidak dapat diubah kembali.',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Colors.grey[500],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (currentRating != null) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.stars_rounded,
                                size: 18,
                                color: Colors.amber,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ).animate().fadeIn(delay: 220.ms),
            ],
          );
        },
      ),
    );
  }

  // Helper Row Detail Informasi Render
  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Logika Pemrosesan Dialog Edit Status Manajemen Admin
  void _showEditStatusDialog(
    BuildContext context,
    WidgetRef ref,
    dynamic item,
  ) {
    final statusList = [
      'Menunggu Driver',
      'Driver Ditugaskan',
      'Dalam Penjemputan',
      'Dalam Pengiriman',
      'Menunggu Verifikasi',
      'Selesai',
      'Dibatalkan',
    ];

    String selectedStatus = statusList.contains(item.status)
        ? item.status
        : statusList.first;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Perbarui Manifes',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
              content: DropdownButtonFormField<String>(
                initialValue: selectedStatus,
                items: statusList
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    setDialogState(() => selectedStatus = newValue);
                  }
                },
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (selectedStatus != item.status) {
                      try {
                        final updateData = {
                          'status': selectedStatus,
                          'driver_id': item.driverId,
                          'tanggal_pickup': item.tanggalPickup,
                          'tanggal_pengiriman': item.tanggalPengiriman,
                          'jumlah_disalurkan': item.jumlahDisalurkan,
                          'catatan': item.catatan ?? '',
                        };
                        await ref
                            .read(distribusiActionProvider.notifier)
                            .updateDistribusi(item.id, updateData, () {
                              ref.invalidate(distribusiListProvider);
                              ref.invalidate(distribusiDetailProvider(item.id));
                              ref.invalidate(penerimaDashboardProvider);
                            });
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Status berhasil diperbarui'),
                          ),
                        );
                        Navigator.pop(context);
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('Gagal: $e')));
                      }
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Logika Pemrosesan Aksi Penghapusan Manifes Terpusat
  Future<void> _handleDeleteDistribusi(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Manifes'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus data manifes pengiriman logistik ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    try {
      await ref.read(distribusiActionProvider.notifier).deleteDistribusi(
        id,
        () {
          ref.invalidate(distribusiListProvider);
          ref.invalidate(penerimaDashboardProvider);
        },
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data distribusi berhasil dihapus')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus data: $e')));
    }
  }
}
