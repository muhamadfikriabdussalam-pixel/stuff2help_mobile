import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../providers/barang_provider.dart';
import '../../../core/providers/kategori_provider.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/theme/app_colors.dart';

class BarangFormScreen extends ConsumerStatefulWidget {
  const BarangFormScreen({super.key});

  @override
  ConsumerState<BarangFormScreen> createState() => _BarangFormScreenState();
}

class _BarangFormScreenState extends ConsumerState<BarangFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final namaController = TextEditingController();
  final deskripsiController = TextEditingController();
  final jumlahController = TextEditingController();

  int kategoriId = 1;
  String kondisi = 'Baik';

  // State untuk menangani Media File Foto
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // Untuk mencegah double submit
  bool _isSubmitting = false;

  @override
  void dispose() {
    namaController.dispose();
    deskripsiController.dispose();
    jumlahController.dispose();
    super.dispose();
  }

  // Fungsi memunculkan/mengambil gambar dari Kamera / Galeri
  void _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 70, // Kompresi gambar agar bandwidth hemat
        maxWidth: 1000,
      );
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengambil gambar: $e')));
    }
  }

  void _showImagePickerBottomSheet() {
    // Jalankan langsung tanpa bottom sheet jika berada di lingkungan Flutter Web
    if (kIsWeb) {
      _pickImage(ImageSource.gallery);
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pilih Foto Barang',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.camera_alt_rounded),
                      label: const Text('Kamera'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.photo_library_rounded),
                      label: const Text('Galeri'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(barangProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Tambah Barang Donasi',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 📸 FRAME UPLOAD FOTO PREVIEW
              Text(
                'Foto Barang Donasi',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showImagePickerBottomSheet,
                child: Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300, width: 1.5),
                  ),
                  child: _selectedImage != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: kIsWeb
                                  ? Image.network(
                                      _selectedImage!.path,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.file(
                                      File(_selectedImage!.path),
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: CircleAvatar(
                                backgroundColor: Colors.black.withValues(
                                  alpha: 0.6,
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    setState(() => _selectedImage = null);
                                  },
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_rounded,
                              size: 42,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Ambil Foto / Pilih File',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // FORM INPUT DATA
              Text(
                'Informasi Detail Barang',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: namaController,
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'Nama Barang',
                  prefixIcon: const Icon(Icons.inventory_2_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Nama barang wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: deskripsiController,
                maxLines: 3,
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'Deskripsi Tambahan (Opsional)',
                  prefixIcon: const Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: jumlahController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'Jumlah Kuantitas Barang',
                  prefixIcon: const Icon(Icons.format_list_numbered_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Jumlah wajib diisi';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Jumlah barang harus berupa angka positif';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Consumer(
                builder: (context, ref, _) {
                  final kategoriList =
                      ref.watch(kategoriListProvider).valueOrNull ??
                      defaultKategoriFallback;
                  final safeKategoriId = kategoriList.any((k) => k.id == kategoriId)
                      ? kategoriId
                      : kategoriList.first.id;

                  return DropdownButtonFormField<int>(
                    initialValue: safeKategoriId,
                    items: kategoriList
                        .map(
                          (k) => DropdownMenuItem<int>(
                            value: k.id,
                            child: Text(k.namaKategori),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => kategoriId = value);
                    },
                    decoration: InputDecoration(
                      labelText: 'Kategori',
                      prefixIcon: const Icon(Icons.category_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: kondisi,
                items: const [
                  DropdownMenuItem(
                    value: 'Baik',
                    child: Text('Baik / Layak Pakai'),
                  ),
                  DropdownMenuItem(
                    value: 'Cukup',
                    child: Text('Cukup / Sedikit Rusak'),
                  ),
                  DropdownMenuItem(
                    value: 'Perlu Perbaikan',
                    child: Text('Perlu Perbaikan'),
                  ),
                ],
                onChanged: (value) => setState(() => kondisi = value!),
                decoration: InputDecoration(
                  labelText: 'Kondisi',
                  prefixIcon: const Icon(Icons.gavel_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              AppButton(
                text: 'Simpan Donasi',
                loading: state.isLoading || _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      // ✅ 1. Siapkan struktur Map biasa untuk menampung field data dasar
      final Map<String, dynamic> payloadMap = {
        'kategori_id': kategoriId,
        'nama_barang': namaController.text,
        'deskripsi': deskripsiController.text,
        'jumlah': int.parse(jumlahController.text),
        'kondisi': kondisi,
      };

      // ✅ 2. Proses upload file fisik membungkus berkas ke MultipartFile sesuai platform
      if (_selectedImage != null) {
        if (kIsWeb) {
          final bytes = await _selectedImage!.readAsBytes();
          payloadMap['foto'] = MultipartFile.fromBytes(
            bytes,
            filename: _selectedImage!.name,
          );
        } else {
          payloadMap['foto'] = await MultipartFile.fromFile(
            _selectedImage!.path,
            filename: _selectedImage!.name,
          );
        }
      }

      // ✅ 3. Konversi map objek menjadi FormData multipart untuk REST API Laravel
      final formDataPayload = FormData.fromMap(payloadMap);

      await ref.read(barangProvider.notifier).createBarang(formDataPayload);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${namaController.text}" berhasil ditambahkan!'),
          backgroundColor: Colors.green.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } on DioException catch (e) {
      String message = 'Gagal menambahkan barang. ';
      if (e.response?.data != null && e.response?.data['message'] != null) {
        message += e.response?.data['message'];
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        message += 'Server terlalu lama merespons.';
      } else if (e.type == DioExceptionType.connectionError) {
        message += 'Periksa koneksi internet Anda.';
      } else {
        message += '${e.message}';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terjadi kesalahan sistem'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}
