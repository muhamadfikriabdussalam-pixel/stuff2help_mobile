import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/providers/kategori_provider.dart';
import '../../../core/utils/error_helper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/theme/app_colors.dart';
import '../models/permintaan_model.dart';
import '../providers/permintaan_provider.dart';

class EditPermintaanScreen extends ConsumerStatefulWidget {
  final PermintaanModel permintaan;

  const EditPermintaanScreen({super.key, required this.permintaan});

  @override
  ConsumerState<EditPermintaanScreen> createState() =>
      _EditPermintaanScreenState();
}

class _EditPermintaanScreenState extends ConsumerState<EditPermintaanScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController judulController;
  late TextEditingController jumlahController;
  late TextEditingController deskripsiController;

  late int kategoriId;
  late String prioritas;

  // Mapping ikon untuk masing-masing kategori bantuan
  final List<Map<String, dynamic>> kategoriList = [
    {'id': 1, 'nama': 'Pakaian', 'icon': Icons.checkroom_rounded},
    {'id': 2, 'nama': 'Buku', 'icon': Icons.menu_book_rounded},
    {'id': 3, 'nama': 'Elektronik', 'icon': Icons.devices_rounded},
  ];

  // Mapping warna untuk tingkat prioritas urgensi kebutuhan
  final List<Map<String, dynamic>> prioritasList = [
    {'nama': 'Rendah', 'color': Colors.blueGrey},
    {'nama': 'Sedang', 'color': Colors.orange},
    {'nama': 'Tinggi', 'color': Colors.redAccent},
  ];

  @override
  void initState() {
    super.initState();
    judulController = TextEditingController(
      text: widget.permintaan.judulPermintaan,
    );
    jumlahController = TextEditingController(
      text: widget.permintaan.jumlah.toString(),
    );
    deskripsiController = TextEditingController(
      text: widget.permintaan.deskripsi ?? '',
    );
    kategoriId = widget.permintaan.kategoriId;
    prioritas = widget.permintaan.prioritas;
  }

  @override
  void dispose() {
    judulController.dispose();
    jumlahController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Menghubungkan visual state loading dengan ActionNotifier dari Riverpod
    final actionState = ref.watch(permintaanActionProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Ubah Rincian Data'),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 📝 SECTION INPUT UTAMA (CARD PREMIUM)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informasi Kebutuhan Barang',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Input 1: Judul Permintaan
                      _buildTextField(
                        controller: judulController,
                        label: 'Judul Permintaan',
                        hint: 'Contoh: Paket Seragam Sekolah Anak',
                        icon: Icons.edit_note_rounded,
                        validator: (v) => v!.trim().isEmpty
                            ? 'Judul permintaan harus diisi'
                            : null,
                      ),
                      const SizedBox(height: 18),

                      // Input 2: Jumlah Barang
                      _buildTextField(
                        controller: jumlahController,
                        label: 'Jumlah Kebutuhan',
                        hint: 'Masukkan total unit barang',
                        icon: Icons.pin_rounded,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v!.trim().isEmpty) return 'Jumlah harus diisi';
                          final num = int.tryParse(v);
                          if (num == null || num <= 0) {
                            return 'Harus berupa angka positif';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      // Input 3: Deskripsi Lengkap
                      _buildTextField(
                        controller: deskripsiController,
                        label: 'Deskripsi Tambahan',
                        hint:
                            'Sebutkan ukuran, warna, atau alasan urgensi kebutuhan...',
                        icon: Icons.description_rounded,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ).animate().fadeIn(),
                const SizedBox(height: 24),

                // 🗂️ SECTION SELECTOR KATEGORI (MODERN CHOICE TILES)
                Text(
                  'Pilih Kategori Kebutuhan',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  child: Builder(
                    builder: (context) {
                      final categories =
                          ref.watch(kategoriListProvider).valueOrNull ??
                          defaultKategoriFallback;
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final item = categories[index];
                          final isSelected = kategoriId == item.id;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 10),
                            child: ChoiceChip(
                              avatar: Icon(
                                item.icon,
                                size: 16,
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.black54,
                              ),
                              label: Text(item.namaKategori),
                              selected: isSelected,
                              onSelected: (_) =>
                                  setState(() => kategoriId = item.id),
                              selectedColor: AppColors.primary.withValues(
                                alpha: 0.12,
                              ),
                              backgroundColor: Colors.white,
                              labelStyle: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.grey.withValues(alpha: 0.2),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              showCheckmark: false,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ).animate().fadeIn(delay: 100.ms),
                const SizedBox(height: 24),

                // 🚨 SECTION SELECTOR PRIORITAS (URGENSI BADGES)
                Text(
                  'Tingkat Prioritas Urgensi',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: prioritasList.map((item) {
                    final isSelected = prioritas == item['nama'];
                    final Color mainColor = item['color'];

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => prioritas = item['nama']),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? mainColor : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? mainColor
                                  : Colors.grey.withValues(alpha: 0.2),
                              width: 1,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: mainColor.withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Text(
                            item['nama'],
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ).animate().fadeIn(delay: 150.ms),
                const SizedBox(height: 36),

                // 🚀 ACTION SUBMIT BUTTON
                AppButton(
                  text: 'Simpan Perubahan',
                  loading: actionState.isLoading,
                  onPressed: _updatePermintaan,
                ).animate().fadeIn(delay: 200.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper Custom input Textfield Refactored dengan Outline Premium E-Commerce
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: Colors.grey[400]),
        labelStyle: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 13),
        hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 12),
        floatingLabelStyle: GoogleFonts.poppins(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        contentPadding: const EdgeInsets.all(16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }

  // Pemrosesan Submit Form dengan Action Notifier Terpusat
  Future<void> _updatePermintaan() async {
    if (!_formKey.currentState!.validate()) return;

    final dataPayload = {
      'kategori_id': kategoriId,
      'judul_permintaan': judulController.text.trim(),
      'jumlah': int.parse(jumlahController.text.trim()),
      'deskripsi': deskripsiController.text.trim(),
      'prioritas': prioritas,
    };

    try {
      await ref.read(permintaanActionProvider.notifier).updatePermintaan(
        widget.permintaan.id,
        dataPayload,
        () {
          ref.invalidate(permintaanProvider);
          ref.invalidate(permintaanDetailProvider(widget.permintaan.id));

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Permintaan berhasil diperbarui'),
              backgroundColor: AppColors.primary,
            ),
          );
          Navigator.pop(context);
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ErrorHelper.parse(e, fallback: 'Gagal memperbarui permintaan'),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
}
