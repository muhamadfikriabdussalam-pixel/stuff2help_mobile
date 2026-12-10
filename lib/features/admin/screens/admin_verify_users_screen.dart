import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/error_helper.dart';
import '../../../core/utils/pagination_helper.dart';
import '../../../core/widgets/app_empty.dart';
import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../models/user_model.dart';

final adminUsersProvider = FutureProvider<List<UserModel>>((ref) async {
  final list = await PaginationHelper.fetchAll('/users');
  return list
      .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
});

class AdminVerifyUsersScreen extends ConsumerStatefulWidget {
  const AdminVerifyUsersScreen({super.key});

  @override
  ConsumerState<AdminVerifyUsersScreen> createState() =>
      _AdminVerifyUsersScreenState();
}

class _AdminVerifyUsersScreenState
    extends ConsumerState<AdminVerifyUsersScreen> {
  String _statusFilter = 'Semua';
  String _roleFilter = 'Semua';
  int? _processingUserId;

  Future<void> _toggleVerify(UserModel user, bool targetVerified) async {
    setState(() => _processingUserId = user.id);
    try {
      await DioClient.dio.put(
        '/users/${user.id}/verify',
        data: {'is_verified': targetVerified},
      );
      ref.invalidate(adminUsersProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            targetVerified
                ? '${user.nama} berhasil diverifikasi'
                : 'Verifikasi ${user.nama} dicabut',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorHelper.parse(e)),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _processingUserId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(adminUsersProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Verifikasi Pengguna'),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Semua', 'Belum Terverifikasi', 'Terverifikasi']
                        .map((label) {
                          final selected = _statusFilter == label;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _statusFilter = label),
                              selectedColor:
                                  AppColors.primary.withValues(alpha: 0.14),
                              labelStyle: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight:
                                    selected ? FontWeight.bold : FontWeight.w500,
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          );
                        })
                        .toList(),
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Semua', 'Driver', 'Penerima', 'Donatur']
                        .map((role) {
                          final selected = _roleFilter == role;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(role),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _roleFilter = role),
                              selectedColor:
                                  Colors.blue.withValues(alpha: 0.12),
                              labelStyle: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight:
                                    selected ? FontWeight.bold : FontWeight.w500,
                                color: selected
                                    ? Colors.blue.shade800
                                    : AppColors.textSecondary,
                              ),
                            ),
                          );
                        })
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: usersAsync.when(
              loading: () => const AppLoading(),
              error: (e, _) => AppError(
                message: ErrorHelper.parse(e),
                onRetry: () => ref.invalidate(adminUsersProvider),
              ),
              data: (users) {
                final filtered = users.where((u) {
                  if (u.role == 'Admin') return false;
                  if (_roleFilter != 'Semua' && u.role != _roleFilter) {
                    return false;
                  }
                  if (_statusFilter == 'Belum Terverifikasi' && u.isVerified) {
                    return false;
                  }
                  if (_statusFilter == 'Terverifikasi' && !u.isVerified) {
                    return false;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return const AppEmpty(
                    message: 'Tidak ada pengguna yang cocok dengan filter',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(adminUsersProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final u = filtered[index];
                      final isBusy = _processingUserId == u.id;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFEDF0F2)),
                        ),
                        child: Row(
                          children: [
                            UserAvatar(
                              radius: 24,
                              fotoUrl: u.fotoProfil,
                              name: u.nama,
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.12),
                              foregroundColor: AppColors.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    u.nama,
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${u.role} • ${u.email}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: u.isVerified
                                          ? Colors.green.withValues(alpha: 0.1)
                                          : Colors.orange.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      u.isVerified
                                          ? 'Terverifikasi'
                                          : 'Belum Verifikasi',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: u.isVerified
                                            ? Colors.green.shade700
                                            : Colors.orange.shade800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: isBusy
                                  ? null
                                  : () => _toggleVerify(u, !u.isVerified),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: u.isVerified
                                    ? Colors.grey.shade200
                                    : AppColors.primary,
                                foregroundColor: u.isVerified
                                    ? Colors.black87
                                    : Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: isBusy
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      u.isVerified ? 'Cabut' : 'Verifikasi',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
