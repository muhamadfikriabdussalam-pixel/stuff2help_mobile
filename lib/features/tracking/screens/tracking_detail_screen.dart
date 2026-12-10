import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/tracking_provider.dart';

class TrackingDetailScreen extends ConsumerWidget {
  final int distribusiId;
  const TrackingDetailScreen({super.key, required this.distribusiId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTracking = ref.watch(trackingHistoryProvider(distribusiId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'Pelacakan Real-time',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: () =>
                ref.invalidate(trackingHistoryProvider(distribusiId)),
          ),
        ],
      ),
      body: asyncTracking.when(
        loading: () => const AppLoading(),
        error: (e, st) => AppError(
          message: e.toString(),
          onRetry: () => ref.invalidate(trackingHistoryProvider(distribusiId)),
        ),
        data: (trackingList) {
          if (trackingList.isEmpty) {
            return Center(
              child: Text(
                'Belum ada riwayat pergerakan koordinat.',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
            );
          }

          final latest = trackingList.first;

          // Generate polyline rute perjalanan kurir dari titik awal hingga terakhir
          final List<LatLng> polylinePoints = trackingList
              .map((t) => LatLng(t.latitude, t.longitude))
              .toList();

          return Stack(
            children: [
              // 🗺️ LAYER 1: FULL SCREEN MODERN INTERACTIVE MAP
              FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(latest.latitude, latest.longitude),
                  initialZoom: 14.5,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.stuff2help_mobile',
                  ),
                  // Rute Garis Perjalanan Kurir (Polyline) ala Gojek
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: polylinePoints,
                        color: AppColors.primary.withValues(alpha: 0.75),
                        strokeWidth: 4.5,
                        borderColor: Colors.white,
                        borderStrokeWidth: 1.5,
                      ),
                    ],
                  ),
                  // Marker Posisi Driver Saat Ini
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(latest.latitude, latest.longitude),
                        width: 50,
                        height: 50,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Animate(
                              effects: const [FadeEffect(), ScaleEffect()],
                              onPlay: (controller) =>
                                  controller.repeat(reverse: true),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.25,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.local_shipping_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // 🎴 LAYER 2: OVERLAY FLOATING SHEET INFO & TIMELINE LOGISTIK
              DraggableScrollableSheet(
                initialChildSize: 0.38,
                minChildSize: 0.20,
                maxChildSize: 0.85,
                builder: (context, scrollController) {
                  return Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 16,
                          offset: Offset(0, -4),
                        ),
                      ],
                    ),
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      children: [
                        // Handle Bar Geser Atas Bawah
                        Center(
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 12),
                            width: 48,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2.5),
                            ),
                          ),
                        ),

                        // 🏷️ SECTION INFO DRIVER & REFRESH TIME
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primary.withValues(
                                alpha: 0.1,
                              ),
                              child: const Icon(
                                Icons.person_pin_rounded,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    latest.driver?.nama ?? 'Mitra Kurir',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Pembaruan Terakhir: ${latest.formattedTime} WIB',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'AKTIF',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFF1F3F5),
                        ),
                        const SizedBox(height: 18),

                        // 📋 SECTION VERTICAL TIMELINE LOGISTIK RUTE
                        Text(
                          'Riwayat Manifes Posisi',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Loop data koordinat untuk dijadikan rute vertikal logistik profesional
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: trackingList.length,
                          itemBuilder: (context, index) {
                            final tracking = trackingList[index];
                            final bool isFirst = index == 0;
                            final bool isLast =
                                index == trackingList.length - 1;

                            return IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Batang Indikator Titik Timeline Vertikal
                                  Column(
                                    children: [
                                      Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: isFirst
                                              ? AppColors.primary
                                              : Colors.grey[300],
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isFirst
                                                ? AppColors.primary.withValues(
                                                    alpha: 0.25,
                                                  )
                                                : Colors.white,
                                            width: isFirst ? 3.5 : 2,
                                          ),
                                        ),
                                      ),
                                      if (!isLast)
                                        Expanded(
                                          child: Container(
                                            width: 2,
                                            color: Colors.grey[200],
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(width: 16),

                                  // Detail Data Koordinat / Geolocation Log Paket
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 16,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                isFirst
                                                    ? 'Posisi Terkini Kurir'
                                                    : 'Checkpoint #${trackingList.length - index}',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 13,
                                                  fontWeight: isFirst
                                                      ? FontWeight.bold
                                                      : FontWeight.w600,
                                                  color: isFirst
                                                      ? AppColors.textPrimary
                                                      : AppColors.textSecondary,
                                                ),
                                              ),
                                              Text(
                                                '${tracking.formattedDate} - ${tracking.formattedTime}',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 11,
                                                  color:
                                                      AppColors.textSecondary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Koordinat Gealocator: [${tracking.latitude.toStringAsFixed(6)}, ${tracking.longitude.toStringAsFixed(6)}]',
                                            style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
