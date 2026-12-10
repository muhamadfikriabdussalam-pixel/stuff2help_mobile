import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:developer' as dev;

import '../../../core/utils/error_helper.dart';
import '../../../core/widgets/app_empty.dart';
import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../providers/voucher_provider.dart';
import 'riwayat_voucher_screen.dart';

class VoucherListScreen extends ConsumerWidget {
  const VoucherListScreen({super.key});

  static const _primaryGreen = Color(0xFF14532D);
  static const _accentGreenBg = Color(0xFFE8F5E9);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    dev.log('🟢 VoucherListScreen build dimulai');

    final async = ref.watch(voucherListProvider);

    dev.log('🟢 State voucher: ${async.runtimeType}');

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: CustomAppBar(
        title: 'Tukar Reward Voucher',
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: Colors.white),
            tooltip: 'Riwayat Penukaran',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RiwayatVoucherScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: async.when(
        loading: () {
          dev.log('🔄 Voucher loading...');
          return const AppLoading();
        },
        error: (e, st) {
          dev.log('❌ Voucher error: $e');
          return AppError(
            message: e.toString(),
            onRetry: () => ref.invalidate(voucherListProvider),
          );
        },
        data: (items) {
          dev.log('✅ Voucher data: ${items.length} items');
          if (items.isEmpty) {
            return const AppEmpty(
              message: 'Belum ada voucher menarik tersedia saat ini.',
            );
          }

          return RefreshIndicator(
            color: _primaryGreen,
            onRefresh: () async => ref.invalidate(voucherListProvider),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];
                return _buildDonorVoucherTicket(context, ref, item);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildDonorVoucherTicket(
    BuildContext context,
    WidgetRef ref,
    dynamic item,
  ) {
    final bool isAvailable = item.isActive;
    final bool isStokHabis = item.stok <= 0;

    final Color statusBg = isAvailable
        ? _accentGreenBg
        : const Color(0xFFFFEBEE);
    final Color statusText = isAvailable
        ? _primaryGreen
        : const Color(0xFFC62828);
    final String statusLabel = isAvailable
        ? 'TERSEDIA'
        : (isStokHabis ? 'STOK HABIS' : 'NONAKTIF');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              top: 70,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: const Color(0xFFF9FAFB),
              ),
            ),
            Positioned(
              left: -10,
              top: 70,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: const Color(0xFFF9FAFB),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 5,
                  color: isAvailable ? _primaryGreen : Colors.grey.shade400,
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.namaVoucher,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1E293B),
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              statusLabel,
                              style: GoogleFonts.poppins(
                                color: statusText,
                                fontWeight: FontWeight.bold,
                                fontSize: 9,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (item.deskripsi != null && item.deskripsi!.isNotEmpty)
                        Text(
                          item.deskripsi!,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            height: 1.4,
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: List.generate(
                            40,
                            (index) => Expanded(
                              child: Container(
                                color: index % 2 == 0
                                    ? Colors.transparent
                                    : Colors.grey.shade200,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF9E6),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFFFE082),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.stars_rounded,
                                  size: 18,
                                  color: Colors.amber,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${item.poinDibutuhkan}',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFFB78103),
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  ' Poin',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFB78103),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 15,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Sisa Stok: ',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              Text(
                                '${item.stok} Unit',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isStokHabis
                                      ? Colors.red
                                      : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: isAvailable
                              ? () =>
                                    _showRedeemConfirmation(context, ref, item)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryGreen,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey.shade200,
                            disabledForegroundColor: Colors.grey.shade400,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isAvailable
                                ? 'Tukar Sekarang'
                                : 'Voucher Tidak Tersedia',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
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
    );
  }

  void _showRedeemConfirmation(
    BuildContext context,
    WidgetRef ref,
    dynamic item,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Konfirmasi Penukaran',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text(
          'Yakin ingin menukar akumulasi saldo sejumlah ${item.poinDibutuhkan} poin Anda untuk mendapatkan item klaim "${item.namaVoucher}"?',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: Colors.grey.shade600,
            height: 1.4,
          ),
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
              backgroundColor: _primaryGreen,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Tukar',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      dev.log('🔄 Redeem voucher ID: ${item.id}');
      final action = ref.read(voucherActionProvider);
      final result = await action.redeemVoucher(item.id);
      dev.log('✅ Redeem berhasil: $result');

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Selamat! E-Voucher Anda berhasil di-redeem.',
          ),
          backgroundColor: _primaryGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e, stack) {
      dev.log('❌ Error redeem: $e', stackTrace: stack);
      if (!context.mounted) return;

      final cleanMessage = ErrorHelper.parse(
        e,
        fallback: 'Gagal menukar voucher',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cleanMessage),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
}
