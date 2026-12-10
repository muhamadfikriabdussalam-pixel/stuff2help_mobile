import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_button.dart';
import '../../../models/barang_donasi_model.dart';
import '../providers/barang_provider.dart';

class BarangEditScreen extends ConsumerStatefulWidget {
  final BarangDonasi barang;

  const BarangEditScreen({super.key, required this.barang});

  @override
  ConsumerState<BarangEditScreen> createState() => _BarangEditScreenState();
}

class _BarangEditScreenState extends ConsumerState<BarangEditScreen> {
  late TextEditingController namaController;
  late TextEditingController deskripsiController;
  late String kondisi;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    namaController = TextEditingController(text: widget.barang.namaBarang);
    deskripsiController = TextEditingController(
      text: widget.barang.deskripsi ?? '',
    );
    const validConditions = ['Baik', 'Cukup', 'Perlu Perbaikan'];
    kondisi = validConditions.contains(widget.barang.kondisi)
        ? widget.barang.kondisi
        : 'Baik';
  }

  @override
  void dispose() {
    namaController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Edit Barang Donasi',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E5631),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(12),
                // Menggunakan .withValues() untuk memperbaiki peringatan deprecated
                border: Border.all(
                  color: const Color(0xFF1E5631).withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF1E5631),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Perubahan data akan langsung memperbarui inventaris sistem.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.green[900],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    // Menggunakan .withValues() untuk memperbaiki peringatan deprecated
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'INFORMASI BARANG',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[500],
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: namaController,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      labelText: 'Nama Barang',
                      prefixIcon: const Icon(
                        Icons.shopping_bag_outlined,
                        color: Color(0xFF1E5631),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8F9FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF1E5631),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: deskripsiController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi',
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(bottom: 40),
                        child: Icon(
                          Icons.description_outlined,
                          color: Color(0xFF1E5631),
                        ),
                      ),
                      alignLabelWithHint: true,
                      filled: true,
                      fillColor: const Color(0xFFF8F9FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF1E5631),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  DropdownButtonFormField<String>(
                    initialValue: kondisi,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    icon: const Icon(
                      Icons.arrow_drop_down_circle_outlined,
                      color: Color(0xFF1E5631),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Baik', child: Text('Baik')),
                      DropdownMenuItem(value: 'Cukup', child: Text('Cukup')),
                      DropdownMenuItem(
                        value: 'Perlu Perbaikan',
                        child: Text('Perlu Perbaikan'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => kondisi = value);
                    },
                    decoration: InputDecoration(
                      labelText: 'Kondisi',
                      prefixIcon: const Icon(
                        Icons.gavel_outlined,
                        color: Color(0xFF1E5631),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8F9FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF1E5631),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      text: 'Simpan Perubahan',
                      loading: _isLoading,
                      onPressed: _updateBarang,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateBarang() async {
    if (namaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama barang tidak boleh kosong'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(barangRepositoryProvider);

      await repository.updateBarang(widget.barang.id, {
        'kategori_id': widget.barang.kategoriId,
        'nama_barang': namaController.text,
        'deskripsi': deskripsiController.text,
        'kondisi': kondisi,
        'status': widget.barang.status,
        'foto_url': widget.barang.fotoUrl,
      });

      ref.invalidate(barangProvider);
      ref.invalidate(barangDetailProvider(widget.barang.id));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Barang berhasil diperbarui'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      // 👈 Sudah diperbaiki menjadi 'finally' dengan benar
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
