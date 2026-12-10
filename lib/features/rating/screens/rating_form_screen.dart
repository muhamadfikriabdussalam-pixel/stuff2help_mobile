import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/rating_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';

class RatingFormScreen extends ConsumerStatefulWidget {
  final int distribusiId;

  const RatingFormScreen({super.key, required this.distribusiId});

  @override
  ConsumerState<RatingFormScreen> createState() => _RatingFormScreenState();
}

class _RatingFormScreenState extends ConsumerState<RatingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ulasanCtrl = TextEditingController();

  int _rating = 5;
  bool _isLoading = false;

  @override
  void dispose() {
    _ulasanCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final action = ref.read(ratingActionProvider);
      await action.submitRating(
        distribusiId: widget.distribusiId,
        rating: _rating.toDouble(),
        ulasan: _ulasanCtrl.text.trim(),
      );
      ref.invalidate(penerimaDashboardProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Rating berhasil diberikan!',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: const Color(0xFF2E7D32),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      String message = 'Gagal memberikan rating: $e';
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map<String, dynamic>) {
          if (data.containsKey('message')) {
            message = data['message'] as String;
          } else if (data.containsKey('errors')) {
            final errors = data['errors'] as Map<String, dynamic>;
            message = errors.values.map((v) => v.join(', ')).join('; ');
          }
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal: $message', style: GoogleFonts.poppins()),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Beri Rating Driver'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 📦 CARD UTAMA INPUT RATING
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    // Gambar/Icon Ilustrasi Feedback
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.rate_review_rounded,
                        size: 40,
                        color: Colors.amber,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Bagaimana pengalaman Anda dengan driver?',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // INPUT COMPONENT: SELEKSI BINTANG
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starValue = index + 1;
                        final isSelected = starValue <= _rating;
                        return IconButton(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              constraints: const BoxConstraints(),
                              icon: Icon(
                                isSelected
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: Colors.amber,
                                size: 44,
                              ),
                              onPressed: () =>
                                  setState(() => _rating = starValue),
                            )
                            .animate(target: isSelected ? 1 : 0)
                            .scale(
                              begin: const Offset(1, 1),
                              end: const Offset(1.15, 1.15),
                              curve: Curves.easeOutBack,
                              duration: 150.ms,
                            );
                      }),
                    ),
                    const SizedBox(height: 12),

                    // INDIKATOR SKOR TEXT
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F3F5),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        '$_rating / 5.0',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // INPUT COMPONENT: FORM ULASAN / KOMENTAR
                    TextFormField(
                      controller: _ulasanCtrl,
                      maxLines: 4,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        labelText: 'Tulis Ulasan atau Komentar (opsional)',
                        labelStyle: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.grey[500],
                        ),
                        alignLabelWithHint: true,
                        hintText: 'Ceritakan detail pelayanan driver...',
                        hintStyle: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.grey[400],
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8F9FA),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFFE9ECEF),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.05, end: 0),
              const SizedBox(height: 24),

              // BUTTON ACTION SUBMIT
              AppButton(
                text: 'Kirim Rating & Ulasan',
                loading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
