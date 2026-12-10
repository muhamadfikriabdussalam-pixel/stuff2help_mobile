import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../providers/matching_provider.dart';

class MatchingDetailScreen extends ConsumerWidget {
  final int matchingId;

  const MatchingDetailScreen({super.key, required this.matchingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(matchingDetailProvider(matchingId));
    final actionState = ref.watch(matchingActionProvider);

    // Tema Warna Konsisten Admin Portal
    const primaryGreen = Color(0xFF14532D);
    const accentGreenBg = Color(0xFFE8F5E9);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: const CustomAppBar(title: 'Detail Matching'),
      body: detailAsync.when(
        loading: () => const AppLoading(),
        error: (e, st) => AppError(
          message: e.toString(),
          onRetry: () => ref.invalidate(matchingDetailProvider(matchingId)),
        ),
        data: (matching) {
          // Logika Penentuan Status Final (Support Huruf Kapital/Kecil)
          final statusLower = matching.status.toLowerCase();
          final bool isFinal =
              statusLower == 'disetujui' ||
              statusLower == 'approved' ||
              statusLower == 'ditolak' ||
              statusLower == 'rejected';
          final bool showActions = !isFinal;

          // --- LOGIKA PEWARNAAN BADGE STATUS ---
          Color statusBg = Colors.grey[100]!;
          Color statusText = Colors.grey[700]!;

          if (statusLower == 'disetujui' || statusLower == 'approved') {
            statusBg = accentGreenBg;
            statusText = primaryGreen;
          } else if (statusLower == 'direkomendasikan' ||
              statusLower == 'pending') {
            statusBg = const Color(0xFFFFF3E0); // Oranye Muda
            statusText = const Color(0xFFE65100); // Oranye Tua Kontras
          } else if (statusLower == 'ditolak' || statusLower == 'rejected') {
            statusBg = const Color(0xFFFFEBEE); // Merah Muda
            statusText = const Color(0xFFC62828); // Merah Tua Kontras
          }

          // Skor Kecocokan Badge Color
          Color scoreColor = Colors.orange[700]!;
          Color scoreBg = Colors.orange[50]!;
          if (matching.skorKecocokan >= 80) {
            scoreColor = primaryGreen;
            scoreBg = accentGreenBg;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- CARD UTAMA DETAIL INFO ---
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Bagian Badge Status & Skor
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                matching.status.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: statusText,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: scoreBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.bolt, size: 14, color: scoreColor),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${matching.skorKecocokan.toStringAsFixed(0)}% Match',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: scoreColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                        ),

                        // Detail Barang Donasi
                        _buildSectionHeader(
                          Icons.card_giftcard_rounded,
                          'Barang Donasi',
                          primaryGreen,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          matching.namaBarang,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                        ),

                        // Detail Permintaan Logistik
                        _buildSectionHeader(
                          Icons.assignment_outlined,
                          'Permintaan Barang',
                          Colors.orange[700]!,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          matching.judulPermintaan,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                        ),

                        // Metadata Tambahan
                        Row(
                          children: [
                            Icon(
                              Icons.layers_outlined,
                              size: 16,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Jumlah Rekomendasi Sistem: ',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              '${matching.jumlahRekomendasi} Alternatif',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // --- CONTAINER BOTTOM ACTIONS ---
                if (showActions)
                  Row(
                    children: [
                      // Tombol REJECT (Merah Lembut)
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: actionState.isLoading
                                ? null
                                : () async {
                                    try {
                                      final notifier = ref.read(
                                        matchingActionProvider.notifier,
                                      );
                                      await notifier.rejectMatching(
                                        matching.id,
                                        () {
                                          ref.invalidate(matchingListProvider);
                                          ref.invalidate(
                                            matchingDetailProvider(matching.id),
                                          );
                                        },
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Matching berhasil ditolak',
                                            ),
                                            backgroundColor: Colors.redAccent,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text('Gagal reject: $e'),
                                          ),
                                        );
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFC62828),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text(
                              'Reject',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Tombol APPROVE (Hijau Sukses Admin)
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: actionState.isLoading
                                ? null
                                : () async {
                                    try {
                                      final notifier = ref.read(
                                        matchingActionProvider.notifier,
                                      );
                                      await notifier.approveMatching(
                                        matching.id,
                                        () {
                                          ref.invalidate(matchingListProvider);
                                          ref.invalidate(
                                            matchingDetailProvider(matching.id),
                                          );
                                        },
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Matching berhasil disetujui',
                                            ),
                                            backgroundColor: primaryGreen,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text('Gagal approve: $e'),
                                          ),
                                        );
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: actionState.isLoading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.check_rounded, size: 18),
                            label: Text(
                              actionState.isLoading
                                  ? 'Memproses...'
                                  : 'Approve',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                // --- BANNER INFORMASI JIKA STATUS FINAL ---
                if (isFinal)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Matching ini sudah diproses dan statusnya bersifat final.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}
