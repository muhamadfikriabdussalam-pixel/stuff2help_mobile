import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/error_helper.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_error.dart';
import '../models/matching_model.dart';
import '../providers/matching_provider.dart';
import 'matching_detail_screen.dart';

class MatchingListScreen extends ConsumerWidget {
  const MatchingListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchingAsync = ref.watch(matchingListProvider);
    final actionState = ref.watch(matchingActionProvider);

    // Tema Warna Konsisten sesuai Dashboard Admin
    const primaryGreen = Color(0xFF14532D);
    const accentGreenBg = Color(0xFFE8F5E9);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Smart Matching System',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.black54),
            tooltip: 'Muat ulang',
            onPressed: () => ref.invalidate(matchingListProvider),
          ),
        ],
      ),
      body: matchingAsync.when(
        loading: () => const AppLoading(),
        error: (e, st) => AppError(
          message: e.toString(),
          onRetry: () => ref.invalidate(matchingListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            color: primaryGreen,
            onRefresh: () async {
              ref.invalidate(matchingListProvider);
            },
            child: ListView.builder(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 14,
                bottom: 100,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildMatchingCard(
                  context,
                  item,
                  primaryGreen,
                  accentGreenBg,
                );
              },
            ),
          );
        },
      ),

      // Tombol Generate Tetap Berada di Bawah Layar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: actionState.isLoading
                  ? null
                  : () async {
                      try {
                        await ref
                            .read(matchingActionProvider.notifier)
                            .generateMatching(() {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Kombinasi matching berhasil diperbarui!',
                                  ),
                                  backgroundColor: primaryGreen,
                                ),
                              );
                              ref.invalidate(matchingListProvider);
                            });
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ErrorHelper.parse(
                                e,
                                fallback: 'Gagal memproses matching',
                              ),
                            ),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    },
              icon: actionState.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 18,
                    ),
              label: Text(
                actionState.isLoading
                    ? "Memproses Data..."
                    : "Generate Matching",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 70, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Belum Ada Rekomendasi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Ketuk tombol "Generate Matching" di bawah untuk memproses data logistik.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchingCard(
    BuildContext context,
    MatchingModel item,
    Color primaryGreen,
    Color accentGreenBg,
  ) {
    Color scoreColor = Colors.orange[700]!;
    Color scoreBg = Colors.orange[50]!;
    if (item.skorKecocokan >= 80) {
      scoreColor = primaryGreen;
      scoreBg = accentGreenBg;
    }

    // --- LOGIKA PEWARNAAN STATUS BERDASARKAN INPUT ---
    Color statusBg = Colors.grey[100]!;
    Color statusText = Colors.grey[700]!;

    final statusLower = item.status.toLowerCase();

    if (statusLower == 'disetujui' || statusLower == 'approved') {
      statusBg = accentGreenBg;
      statusText = primaryGreen;
    } else if (statusLower == 'direkomendasikan' || statusLower == 'pending') {
      statusBg = const Color(0xFFFFF3E0); // Oranye Sangat Muda
      statusText = const Color(0xFFE65100); // Oranye Tua Kontras
    } else if (statusLower == 'ditolak' || statusLower == 'rejected') {
      statusBg = const Color(0xFFFFEBEE); // Merah Sangat Muda
      statusText = const Color(0xFFC62828); // Merah Tua Kontras
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(color: Color(0xFFEEEEEE)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MatchingDetailScreen(matchingId: item.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Badge Status Terpilih & Terwarnai Sesuai Kondisi
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.status.toUpperCase(),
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
                        horizontal: 8,
                        vertical: 4,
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
                            '${item.skorKecocokan.toStringAsFixed(0)}% Match',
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
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Icon(
                          Icons.radio_button_checked,
                          size: 16,
                          color: primaryGreen,
                        ),
                        Container(
                          width: 1.5,
                          height: 34,
                          color: Colors.grey[300],
                        ),
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.orange[600],
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.namaBarang,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "Donatur: ${item.donaturNama}",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            item.judulPermintaan,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "Penerima: ${item.penerimaNama}",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.layers_outlined,
                          size: 14,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${item.jumlahRekomendasi} Alternatif Rekomendasi',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          'Detail',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: primaryGreen,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
