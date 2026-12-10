import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/utils/error_helper.dart';
import '../../../models/user_model.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  String _formatImageUrl(String? path) {
    if (path == null || path.isEmpty || path == 'NULL') return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    String baseUrl = DioClient.dio.options.baseUrl;
    if (baseUrl.endsWith('/api')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 4);
    } else if (baseUrl.endsWith('/api/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 5);
    }
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$baseUrl$cleanPath';
  }

  Future<void> _pickAndUpdateProfilePicture(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 500,
      maxHeight: 500,
      imageQuality: 80,
    );
    if (picked == null) return;

    try {
      final imagesBytes = await picked.readAsBytes();

      final formData = FormData.fromMap({
        'foto_profil': MultipartFile.fromBytes(
          imagesBytes,
          filename: picked.name,
        ),
      });

      await ref.read(authProvider.notifier).updateProfile(formData);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto profil berhasil diperbarui'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF2E7D32),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengubah foto: ${ErrorHelper.parse(e)}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
  ) async {
    final formKey = GlobalKey<FormState>();
    final namaCtrl = TextEditingController(text: user.nama);
    final usernameCtrl = TextEditingController(text: user.username);
    final emailCtrl = TextEditingController(text: user.email);
    final noHpCtrl = TextEditingController(text: user.noHp ?? '');
    final alamatCtrl = TextEditingController(text: user.alamat ?? '');
    final kotaCtrl = TextEditingController(text: user.kota ?? '');
    bool isSaving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(sheetContext).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Edit Informasi Profil',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: namaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap',
                        ),
                        validator: (v) =>
                            (v?.trim().isEmpty ?? true) ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: usernameCtrl,
                        decoration: const InputDecoration(labelText: 'Username'),
                        validator: (v) =>
                            (v?.trim().isEmpty ?? true) ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (v) {
                          if (v?.trim().isEmpty ?? true) return 'Wajib diisi';
                          if (!v!.contains('@')) return 'Email tidak valid';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: noHpCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'No. HP'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: alamatCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Alamat'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: kotaCtrl,
                        decoration: const InputDecoration(labelText: 'Kota'),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setSheetState(() => isSaving = true);
                                  try {
                                    final formData = FormData.fromMap({
                                      'nama': namaCtrl.text.trim(),
                                      'username': usernameCtrl.text.trim(),
                                      'email': emailCtrl.text.trim(),
                                      'no_hp': noHpCtrl.text.trim(),
                                      'alamat': alamatCtrl.text.trim(),
                                      'kota': kotaCtrl.text.trim(),
                                    });
                                    await ref
                                        .read(authProvider.notifier)
                                        .updateProfile(formData);
                                    if (!sheetContext.mounted) return;
                                    Navigator.pop(sheetContext);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Profil berhasil diperbarui',
                                          ),
                                          backgroundColor: Color(0xFF2E7D32),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (!sheetContext.mounted) return;
                                    setSheetState(() => isSaving = false);
                                    ScaffoldMessenger.of(sheetContext)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text(ErrorHelper.parse(e)),
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E5631),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Simpan Perubahan',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (user == null && !authState.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(authProvider.notifier).refreshProfile();
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: user == null
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF1E5631),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Memuat data profil...',
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // ================= PREMIUM FLOATING AVATAR HEADER =================
                  SizedBox(
                    height: 220,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Background Gradien Atas Melengkung Modern
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 160,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF1E5631), Color(0xFF2D7A47)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(32),
                                bottomRight: Radius.circular(32),
                              ),
                            ),
                          ),
                        ),

                        // Bingkai Avatar Foto Utama
                        Positioned(
                          top: 90,
                          child: Container(
                            width: 114,
                            height: 114,
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 16,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            // ✅ PERBAIKAN: Gunakan CachedNetworkImage agar lebih robust
                            child: CircleAvatar(
                              backgroundColor: const Color(0xFFF1F3F5),
                              child:
                                  (user.fotoProfil != null &&
                                      user.fotoProfil!.isNotEmpty)
                                  ? ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl: _formatImageUrl(
                                          user.fotoProfil!,
                                        ),
                                        placeholder: (context, url) =>
                                            const CircularProgressIndicator(
                                              color: Color(0xFF1E5631),
                                            ),
                                        errorWidget: (context, url, error) =>
                                            const Icon(
                                              Icons.person,
                                              size: 40,
                                              color: Color(0xFF1E5631),
                                            ),
                                        fit: BoxFit.cover,
                                        width: 106,
                                        height: 106,
                                      ),
                                    )
                                  : Text(
                                      user.nama.isNotEmpty
                                          ? user.nama[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        fontSize: 44,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF1E5631),
                                      ),
                                    ),
                            ),
                          ),
                        ),

                        // Tombol Kamera Melayang
                        Positioned(
                          top: 166,
                          left: MediaQuery.of(context).size.width / 2 + 22,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () =>
                                  _pickAndUpdateProfilePicture(context, ref),
                              customBorder: const CircleBorder(),
                              child: Ink(
                                padding: const EdgeInsets.all(9),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF1E5631),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Informasi Nama & Username Pemilik Akun
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        Text(
                          user.nama,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3142),
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '@${user.username}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // METRIC CARDS (POIN)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            icon: Icons.stars_rounded,
                            iconColor: Colors.amber,
                            label: 'Poin Tersedia',
                            value: '${user.poin} Pts',
                          ),
                        ),
                        if (user.role == 'Driver') ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              icon: Icons.star_rate_rounded,
                              iconColor: Colors.orange,
                              label: 'Rating Driver',
                              value: user.rating.toStringAsFixed(2),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // CONTAINER LIST INFORMASI DETAIL AKUN
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildTileInfo(
                            icon: Icons.email_outlined,
                            iconColor: Colors.blue,
                            title: 'Email',
                            subtitle: user.email,
                          ),
                          _buildDivider(),
                          _buildTileInfo(
                            icon: Icons.badge_outlined,
                            iconColor: Colors.purple,
                            title: 'Role Akun',
                            subtitle: user.role,
                          ),
                          _buildDivider(),
                          _buildTileInfo(
                            icon: Icons.phone_android_outlined,
                            iconColor: Colors.green,
                            title: 'No. Handphone',
                            subtitle: user.noHp ?? '-',
                          ),
                          _buildDivider(),
                          _buildTileInfo(
                            icon: Icons.location_on_outlined,
                            iconColor: Colors.orange,
                            title: 'Alamat Rumah',
                            subtitle: user.alamat ?? '-',
                          ),
                          _buildDivider(),
                          _buildTileInfo(
                            icon: Icons.location_city_outlined,
                            iconColor: Colors.teal,
                            title: 'Kota',
                            subtitle: user.kota ?? '-',
                          ),
                          _buildDivider(),
                          _buildTileInfo(
                            icon: Icons.verified_user_outlined,
                            iconColor: user.isVerified
                                ? Colors.green
                                : Colors.red,
                            title: 'Status Verifikasi',
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: user.isVerified
                                    ? const Color(0xFFE8F5E9)
                                    : const Color(0xFFFFEAEA),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                user.isVerified
                                    ? 'Terverifikasi'
                                    : 'Belum Verifikasi',
                                style: TextStyle(
                                  color: user.isVerified
                                      ? const Color(0xFF2E7D32)
                                      : const Color(0xFFD32F2F),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // BUTTON EDIT PROFIL
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _showEditProfileDialog(context, ref, user),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text(
                          'Edit Informasi Profil',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E5631),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // OUTLINED BUTTON LOGOUT PREMIUM
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              title: const Text(
                                'Logout',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              content: const Text(
                                'Yakin ingin keluar dari akun aplikasi?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(),
                                  child: const Text(
                                    'Batal',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    Navigator.of(dialogContext).pop();
                                    await ref
                                        .read(authProvider.notifier)
                                        .logout();
                                    if (!context.mounted) return;
                                    context.go('/login');
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text('Logout'),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.logout_rounded, size: 20),
                        label: const Text(
                          'Keluar Akun',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: BorderSide(
                            color: Colors.red.shade200,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTileInfo({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey[100],
      indent: 16,
      endIndent: 16,
    );
  }
}
