import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/widgets/app_empty.dart';
import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/tracking_provider.dart';
import '../models/driver_distribusi_model.dart';
import 'tracking_detail_screen.dart';
import '../../../features/distribusi/screens/distribusi_detail_screen.dart';
import '../../distribusi/providers/distribusi_provider.dart';
import '../../bukti/screens/upload_bukti_screen.dart';

class DriverDeliveryScreen extends ConsumerStatefulWidget {
  const DriverDeliveryScreen({super.key});

  @override
  ConsumerState<DriverDeliveryScreen> createState() =>
      _DriverDeliveryScreenState();
}

class _DriverDeliveryScreenState extends ConsumerState<DriverDeliveryScreen> {
  bool _isProcessing = false;

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Lokasi tidak aktif. Nyalakan GPS pada perangkat Anda.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin akses lokasi ditolak oleh pengguna.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi ditolak permanen di pengaturan sistem.');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  Future<void> _handleAction({
    required DriverDistribusi item,
    required String actionType,
    required String endpoint,
  }) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final position = await _getCurrentLocation();
      final now = DateTime.now().toUtc();

      final data = {
        'distribusi_id': item.id,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'waktu_lokasi': now.toIso8601String().replaceFirst('Z', ''),
      };

      final action = ref.read(trackingActionProvider);
      Map<String, dynamic> result;

      switch (actionType) {
        case 'pickup':
          result = await action.startPickup(data);
          break;
        case 'delivery':
          result = await action.startDelivery(data);
          break;
        case 'update_location':
          result = await action.updateLocation(data);
          break;
        case 'complete': // 👈 TAMBAHKAN CASE BARU INI
          // Jika proses selesai membutuhkan upload bukti, pastikan mengarah ke provider yang tepat
          result = await action.updateLocation(
            data,
          ); // Sementara kirim koordinat terakhir
          break;
        default:
          return;
      }

      if (!mounted) return;

      // Tampilan Toast info modern bergaya aplikasi Ride-Hailing
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Status berhasil diperbarui',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      ref.invalidate(driverDistribusiProvider);
      ref.invalidate(distribusiListProvider); // Refresh data distribusi setelah aksi
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal: ${e.toString().replaceAll('Exception:', '')}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncDistribusi = ref.watch(driverDistribusiProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'Manifest Pengiriman',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppColors.textPrimary,
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: asyncDistribusi.when(
        loading: () => const AppLoading(),
        error: (e, st) => AppError(
          message: e.toString(),
          onRetry: () => ref.invalidate(driverDistribusiProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const AppEmpty(
              message: 'Tidak ada tugas pengiriman aktif saat ini.',
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => ref.invalidate(driverDistribusiProvider),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              itemCount: items.length,
              itemBuilder: (_, index) {
                final item = items[index];
                return _buildDeliveryItemCard(item, index);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeliveryItemCard(DriverDistribusi item, int index) {
    return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🏷️ HEADER CARD: ID & BADGE STATUS DARI KURIR
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.receipt_long,
                              color: AppColors.primary,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'TRK-#${item.id}',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      _buildStatusBadge(item.status),
                    ],
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF1F3F5),
                ),

                // 🎯 BODY CARD: INFORMASI BARANG & TIMELINE RUTE LOGISTIK
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nama Barang & Kuantitas Paket
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.inventory_2_rounded,
                              color: Color(0xFF5A626A),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.namaBarang,
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Jumlah Alokasi: ${item.jumlahDisalurkan} Unit',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Informasi Logistik: Lokasi Penjemputan / Alamat Target
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 16,
                                  color: Colors.redAccent,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Tujuan Pengiriman',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(left: 24),
                              child: Text(
                                item.judulPermintaan,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Catatan Pengiriman jika tersedia
                      if (item.catatan != null && item.catatan!.isNotEmpty) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.assignment_outlined,
                              size: 14,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Catatan: "${item.catatan}"',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.orange[800],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Kalender / Jadwal Logistik Paket
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_month,
                                  size: 14,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Pick: ${item.tanggalPickup}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.local_shipping_outlined,
                                  size: 14,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Kirim: ${item.tanggalPengiriman}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ⚡ SECTION ACTION BUTTONS: DINAMIS BERGAYA GOJEK/GRAB
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  color: Colors.white,
                  child: Row(children: _getActionButtons(item)),
                ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: (index * 80).ms)
        .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'Driver Ditugaskan':
        bgColor = Colors.orange.shade50;
        textColor = Colors.orange.shade700;
        break;
      case 'Dalam Penjemputan':
        bgColor = Colors.blue.shade50;
        textColor = Colors.blue.shade700;
        break;
      case 'Dalam Pengiriman':
        bgColor = Colors.purple.shade50;
        textColor = Colors.purple.shade700;
        break;
      case 'Menunggu Verifikasi':
      case 'Terkirim':
      case 'Selesai':
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade700;
        break;
      default:
        bgColor = Colors.grey.shade100;
        textColor = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status,
        style: GoogleFonts.poppins(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  List<Widget> _getActionButtons(DriverDistribusi item) {
    final status = item.status;
    final isProcessing = _isProcessing;

    // Tombol sekunder bawaan (Detail & Riwayat Tracking) yang stylish
    final Widget btnDetailBawaan = InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DistribusiDetailScreen(distribusiId: item.id),
        ),
      ),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Icon(
            Icons.info_outline_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ),
      ),
    );

    final Widget btnTrackingBawaan = InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TrackingDetailScreen(distribusiId: item.id),
        ),
      ),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Icon(
            Icons.map_outlined,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ),
      ),
    );

    // 1. Status: Driver Ditugaskan (Aksi: Mulai Ambil Barang)
    if (status == 'Driver Ditugaskan') {
      return [
        btnDetailBawaan,
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isProcessing
                ? null
                : () => _handleAction(
                    item: item,
                    actionType: 'pickup',
                    endpoint: 'start-pickup',
                  ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(double.infinity, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.local_shipping, size: 16),
            label: Text(
              'Mulai Pickup',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ];
    }

    // 2. Status: Dalam Penjemputan (Aksi: Update Titik GPS / Mulai Berangkat Kirim)
    if (status == 'Dalam Penjemputan') {
      return [
        btnTrackingBawaan,
        const SizedBox(width: 8),
        // ✅ PERBAIKAN: Dibungkus Expanded agar membagi ruang secara adil bersama tombol "Mulai Kirim"
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isProcessing
                ? null
                : () => _handleAction(
                    item: item,
                    actionType: 'update_location',
                    endpoint: 'update-location',
                  ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.primary),
              foregroundColor: AppColors.primary,
              minimumSize: const Size(
                double.infinity,
                40,
              ), // Aman karena sudah dibungkus Expanded
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.my_location, size: 16),
            label: Text(
              'GPS',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isProcessing
                ? null
                : () => _handleAction(
                    item: item,
                    actionType: 'delivery',
                    endpoint: 'start-delivery',
                  ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(double.infinity, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.navigation_rounded, size: 16),
            label: Text(
              'Mulai Kirim',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ];
    }

    // 3. Status: Dalam Pengiriman (Aksi: Realtime Update GPS Koordinat Driver)
    if (status == 'Dalam Pengiriman') {
      return [
        btnTrackingBawaan,
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isProcessing
                ? null
                : () => _handleAction(
                    item: item,
                    actionType: 'update_location',
                    endpoint: 'update-location',
                  ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.purple.shade400),
              foregroundColor: Colors.purple.shade700,
              minimumSize: const Size(double.infinity, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.share_location_rounded, size: 16),
            label: Text(
              'GPS',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UploadBuktiScreen(distribusiId: item.id),
                ),
              ).then((_) {
                ref.invalidate(driverDistribusiProvider);
                ref.invalidate(distribusiListProvider);
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(double.infinity, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
            label: Text(
              'Paket Sampai',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ];
    }

    // 4. Status Selesai / Terkirim
    return [
      btnDetailBawaan,
      const SizedBox(width: 8),
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TrackingDetailScreen(distribusiId: item.id),
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Colors.green.shade300),
            foregroundColor: Colors.green.shade700,
            minimumSize: const Size(double.infinity, 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.history_toggle_off_rounded, size: 16),
          label: Text(
            'Lihat Histori Rute',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ];
  }
}
