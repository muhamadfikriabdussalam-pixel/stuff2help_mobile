import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mime/mime.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/bukti_provider.dart';

class UploadBuktiScreen extends ConsumerStatefulWidget {
  final int distribusiId;
  final String? initialNamaPenerima;

  const UploadBuktiScreen({
    super.key,
    required this.distribusiId,
    this.initialNamaPenerima,
  });

  @override
  ConsumerState<UploadBuktiScreen> createState() => _UploadBuktiScreenState();
}

class _UploadBuktiScreenState extends ConsumerState<UploadBuktiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaPenerimaCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();
  final _waktuCtrl = TextEditingController();

  File? _fotoFile;
  Uint8List? _fotoBytes;
  String? _fotoMimeType;
  String? _fotoFilename;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _waktuCtrl.text = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    if (widget.initialNamaPenerima != null) {
      _namaPenerimaCtrl.text = widget.initialNamaPenerima!;
    }
  }

  @override
  void dispose() {
    _namaPenerimaCtrl.dispose();
    _catatanCtrl.dispose();
    _waktuCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImageFrom(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1200,
    );
    if (picked != null) {
      final detectedMime =
          picked.mimeType ?? lookupMimeType(picked.path) ?? 'image/jpeg';
      final ext = detectedMime.split('/').last;
      final filename = picked.name.isNotEmpty ? picked.name : 'photo.$ext';

      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _fotoBytes = bytes;
          _fotoFile = null;
          _fotoMimeType = detectedMime;
          _fotoFilename = filename;
        });
      } else {
        final file = File(picked.path);
        setState(() {
          _fotoFile = file;
          _fotoBytes = null;
          _fotoMimeType = detectedMime;
          _fotoFilename = filename;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    if (kIsWeb) {
      await _pickImageFrom(ImageSource.gallery);
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _pickImageFrom(ImageSource.camera);
                  },
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Kamera'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _pickImageFrom(ImageSource.gallery);
                  },
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Galeri'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fotoFile == null && _fotoBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ambil foto terlebih dahulu'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final action = ref.read(buktiActionProvider);
      await action.uploadBukti(
        distribusiId: widget.distribusiId,
        fotoFile: _fotoFile,
        fotoBytes: _fotoBytes,
        fotoMimeType: _fotoMimeType!,
        fotoFilename: _fotoFilename!,
        namaPenerima: _namaPenerimaCtrl.text.trim(),
        waktuSerahTerima: _waktuCtrl.text,
        catatan: _catatanCtrl.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Bukti berhasil diunggah, menunggu verifikasi penerima',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      String message = 'Terjadi kesalahan';
      if (e is DioException) {
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          if (responseData.containsKey('debug')) {
            message = 'Debug: ${responseData['debug']}';
          } else if (responseData.containsKey('message')) {
            message = 'Error: ${responseData['message']}';
          } else {
            message = responseData.toString();
          }
        } else if (responseData != null) {
          message = responseData.toString();
        } else {
          message = e.message ?? 'Unknown error';
        }
      } else {
        message = e.toString();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal upload: $message'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Helper untuk membuat border dekoratif kustom
  InputDecoration _buildInputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF8F9FA),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE9ECEF), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _fotoFile != null || _fotoBytes != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Konfirmasi Serah Terima',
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
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 📸 WINDOW BIDIK KAMERA (FOTO BUKTI)
                Text(
                  'Dokumentasi Pengiriman',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 220,
                      decoration: BoxDecoration(
                        color: hasImage
                            ? Colors.black
                            : const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: hasImage
                              ? AppColors.primary
                              : const Color(0xFFDEE2E6),
                          style: hasImage
                              ? BorderStyle.solid
                              : BorderStyle.solid,
                          width: 2,
                        ),
                        boxShadow: [
                          if (hasImage)
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Render Gambar jika ada
                          if (_fotoFile != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.file(
                                _fotoFile!,
                                width: double.infinity,
                                height: 220,
                                fit: BoxFit.cover,
                              ),
                            )
                          else if (_fotoBytes != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.memory(
                                _fotoBytes!,
                                width: double.infinity,
                                height: 220,
                                fit: BoxFit.cover,
                              ),
                            )
                          else
                            // Tampilan placeholder kosongan ala GoSend
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.add_a_photo_rounded,
                                    size: 32,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Ambil Foto Kamera Resmi',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Pastikan paket & wajah penerima terlihat jelas',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),

                          // Tombol Retake melayang kecil jika foto sudah ada
                          if (hasImage)
                            Positioned(
                              bottom: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.flip_camera_ios_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Foto Ulang',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // 📝 FORM MANIFEST SERAH TERIMA
                Text(
                  'Informasi Manifes',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),

                // Field 1: Nama Penerima
                TextFormField(
                  controller: _namaPenerimaCtrl,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: _buildInputDecoration(
                    label: 'Nama Penerima Tertera',
                    icon: Icons.person_rounded,
                  ),
                  validator: (v) =>
                      v?.isEmpty ?? true ? 'Nama penerima wajib diisi' : null,
                ),
                const SizedBox(height: 20),

                // Field 2: Waktu Serah Terima (Read Only Date-Time Picker)
                TextFormField(
                  controller: _waktuCtrl,
                  readOnly: true,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: _buildInputDecoration(
                    label: 'Waktu Penyelesaian Distribusi',
                    icon: Icons.access_time_filled_rounded,
                    suffix: const Icon(
                      Icons.calendar_month_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 7),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 7)),
                    );
                    if (picked != null) {
                      if (!context.mounted) return;
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) {
                        final dt = DateTime(
                          picked.year,
                          picked.month,
                          picked.day,
                          time.hour,
                          time.minute,
                        );
                        _waktuCtrl.text = DateFormat(
                          'yyyy-MM-dd HH:mm:ss',
                        ).format(dt);
                      }
                    }
                  },
                ),
                const SizedBox(height: 20),

                // Field 3: Catatan Pengiriman
                TextFormField(
                  controller: _catatanCtrl,
                  maxLines: 3,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: _buildInputDecoration(
                    label: 'Catatan Lapangan Tambahan (Opsional)',
                    icon: Icons.description_rounded,
                  ),
                ),
                const SizedBox(height: 36),

                // 🚀 ACTION SUBMIT BUTTON
                AppButton(
                  text: 'Selesaikan & Kirim Bukti',
                  loading: _isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
