import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/widgets/app_empty.dart';
import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../providers/voucher_provider.dart';
import 'voucher_form_screen.dart';

class AdminVoucherListScreen extends ConsumerWidget {
  const AdminVoucherListScreen({super.key});

  static const _primaryGreen = Color(0xFF14532D);
  static const _accentGreenBg = Color(0xFFE8F5E9);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(voucherListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: const CustomAppBar(title: 'Kelola Kemitraan Voucher'),

      // Modern Extended FAB ala Tokopedia/Gojek (Lebih Terlihat & Intuitif)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const VoucherFormScreen()),
          );
        },
        backgroundColor: _primaryGreen,
        elevation: 3,
        icon: const Icon(
          Icons.add_circle_outline_rounded,
          color: Colors.white,
          size: 20,
        ),
        label: Text(
          'Tambah Voucher',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: async.when(
        loading: () => const AppLoading(),
        error: (e, st) => AppError(
          message: e.toString(),
          onRetry: () => ref.invalidate(voucherListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const AppEmpty(message: 'Belum ada program voucher aktif.');
          }

          return RefreshIndicator(
            color: _primaryGreen,
            onRefresh: () async => ref.invalidate(voucherListProvider),
            child: ListView.builder(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: 88,
              ), // Bottom padding ekstra agar tidak tertutup FAB
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];
                return _buildModernVoucherCard(context, ref, item);
              },
            ),
          );
        },
      ),
    );
  }

  // --- WIDGET: MODERN TICKET VOUCHER CARD DESIGN (Inspirasi: Shopee/Tokopedia) ---
  Widget _buildModernVoucherCard(
    BuildContext context,
    WidgetRef ref,
    dynamic item,
  ) {
    final statusLower = item.status.toLowerCase();
    final bool isAktif = statusLower == 'aktif';
    final bool isStokHabis = item.stok == 0;

    // Logika pewarnaan status badge
    final Color statusBg = isAktif
        ? (isStokHabis ? const Color(0xFFFFF3E0) : _accentGreenBg)
        : const Color(0xFFFFEBEE);
    final Color statusText = isAktif
        ? (isStokHabis ? const Color(0xFFE65100) : _primaryGreen)
        : const Color(0xFFC62828);
    final String statusDisplay = isAktif
        ? (isStokHabis ? 'STOK HABIS' : 'AKTIF')
        : 'NONAKTIF';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Aksen Dekoratif Sobekkan Tiket Kiri Atas/Bawah (Khas Desain E-Commerce)
            Positioned(
              left: -8,
              top: 40,
              child: CircleAvatar(
                radius: 8,
                backgroundColor: const Color(0xFFF9FAFB),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- BARIS 1: BADGE STATUS & CONTEXTUAL MENU ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          statusDisplay,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: statusText,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),

                      // Bersihkan UI menggunakan PopupMenuButton sebagai pengganti tombol ikon jejeran
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _navigateToEdit(context, item);
                          } else if (value == 'delete') {
                            _showDeleteDialog(context, ref, item);
                          }
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        icon: const Icon(
                          Icons.more_horiz_rounded,
                          color: Colors.grey,
                        ),
                        itemBuilder: (BuildContext context) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: Colors.blue,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Ubah Data',
                                  style: GoogleFonts.poppins(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: Colors.red,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Hapus Program',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // --- BARIS 2: NAMA VOUCHER & DESKRIPSI ---
                  const SizedBox(height: 4),
                  Text(
                    item.namaVoucher,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  if (item.deskripsi != null && item.deskripsi!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.deskripsi!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                  ),

                  // --- BARIS 3: METADATA & PROGRESS STOK ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Sisi Kiri: Nilai Tukar Poin
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kriteria Penukaran',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.stars_rounded,
                                color: Colors.amber,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${item.poinDibutuhkan}',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber.shade900,
                                ),
                              ),
                              Text(
                                ' Poin',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Sisi Kanan: Ketersediaan Sisa Stok (Inspirasi: Bar Flash Sale Tokopedia)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Sisa Ketersediaan',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${item.stok} Unit',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isStokHabis ? Colors.red : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- LOGIKA AKSI: NAVIGASI KE FORM EDIT ---
  void _navigateToEdit(BuildContext context, dynamic item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VoucherFormScreen(voucher: item)),
    );
  }

  // --- LOGIKA AKSI: DIALOG KONFIRMASI HAPUS MODERN ---
  void _showDeleteDialog(
    BuildContext context,
    WidgetRef ref,
    dynamic item,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Program Voucher?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text(
          'Tindakan ini akan menghapus voucher "${item.namaVoucher}" secara permanen dari aplikasi donatur.',
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600),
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
              backgroundColor: const Color(0xFFC62828),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Hapus',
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
      final action = ref.read(voucherActionProvider);
      await action.deleteVoucher(item.id);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Voucher berhasil dihapus dari sistem.'),
          backgroundColor: _primaryGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus data: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
}
