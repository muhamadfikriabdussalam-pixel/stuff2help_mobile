import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/error_helper.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/providers/google_auth_provider.dart'; // ✅ import Google Auth

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _noHpCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _kotaCtrl = TextEditingController();

  String _selectedRole = 'Donatur';
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isGoogleLoading = false; // ✅ State untuk loading tombol Google

  final List<String> _roles = ['Donatur', 'Penerima', 'Driver'];

  @override
  void dispose() {
    _namaCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _noHpCtrl.dispose();
    _alamatCtrl.dispose();
    _kotaCtrl.dispose();
    super.dispose();
  }

  void _navigateByRole(String role) {
    switch (role) {
      case 'Admin':
        context.go('/admin');
        break;
      case 'Donatur':
        context.go('/donatur');
        break;
      case 'Driver':
        context.go('/driver');
        break;
      case 'Penerima':
        context.go('/penerima');
        break;
      default:
        context.go('/login');
    }
  }

  // ✅ Method untuk register dengan Google (ALIHKAN KE CHOOSE ROLE jika user baru)
  Future<void> _registerWithGoogle() async {
    if (_isGoogleLoading) return;
    setState(() => _isGoogleLoading = true);

    try {
      final googleAuth = ref.read(googleAuthProvider);
      final result = await googleAuth.signInWithGoogle();

      if (!mounted) return;

      if (result != null) {
        if (result.isNewUser) {
          context.go('/choose-role', extra: result.user);
        } else {
          _navigateByRole(result.user.role);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal daftar dengan Google: ${ErrorHelper.parse(e)}'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final data = {
        'nama': _namaCtrl.text.trim(),
        'username': _usernameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'password': _passwordCtrl.text,
        'password_confirmation': _confirmPasswordCtrl.text,
        'role': _selectedRole,
        'no_hp': _noHpCtrl.text.trim(),
        'alamat': _alamatCtrl.text.trim(),
        'kota': _kotaCtrl.text.trim(),
      };

      await ref.read(authProvider.notifier).register(data);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registrasi berhasil, silakan login'),
          backgroundColor: AppColors.primary,
        ),
      );
      context.go('/login');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registrasi gagal: ${ErrorHelper.parse(e)}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Daftar Akun',
        showBackButton: true,
        actions: null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Buat akun baru',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 8),
              Text(
                'Isi data diri dengan benar',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
              const SizedBox(height: 24),

              // Nama
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: (v) => v?.isEmpty ?? true ? 'Wajib diisi' : null,
              ).animate().fadeIn(duration: 300.ms, delay: 150.ms),

              const SizedBox(height: 16),

              // Username
              TextFormField(
                controller: _usernameCtrl,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (v) => v?.isEmpty ?? true ? 'Wajib diisi' : null,
              ).animate().fadeIn(duration: 300.ms, delay: 200.ms),

              const SizedBox(height: 16),

              // Email
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) {
                  if (v?.isEmpty ?? true) return 'Wajib diisi';
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v!)) {
                    return 'Email tidak valid';
                  }
                  return null;
                },
              ).animate().fadeIn(duration: 300.ms, delay: 250.ms),

              const SizedBox(height: 16),

              // Password
              TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (v) {
                  if (v?.isEmpty ?? true) return 'Wajib diisi';
                  if (v!.length < 8) return 'Minimal 8 karakter';
                  return null;
                },
              ).animate().fadeIn(duration: 300.ms, delay: 300.ms),

              const SizedBox(height: 16),

              // Konfirmasi Password
              TextFormField(
                controller: _confirmPasswordCtrl,
                obscureText: _obscureConfirmPassword,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () => setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword,
                    ),
                  ),
                ),
                validator: (v) {
                  if (v?.isEmpty ?? true) return 'Wajib diisi';
                  if (v != _passwordCtrl.text) {
                    return 'Konfirmasi password tidak cocok';
                  }
                  return null;
                },
              ).animate().fadeIn(duration: 300.ms, delay: 320.ms),

              const SizedBox(height: 16),

              // No HP
              TextFormField(
                controller: _noHpCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'No. HP',
                ),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'No. HP wajib diisi' : null,
              ).animate().fadeIn(duration: 300.ms, delay: 350.ms),

              const SizedBox(height: 16),

              // Alamat
              TextFormField(
                controller: _alamatCtrl,
                decoration: const InputDecoration(
                  labelText: 'Alamat',
                ),
                maxLines: 2,
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Alamat wajib diisi' : null,
              ).animate().fadeIn(duration: 300.ms, delay: 400.ms),

              const SizedBox(height: 16),

              // Kota
              TextFormField(
                controller: _kotaCtrl,
                decoration: const InputDecoration(labelText: 'Kota'),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Kota wajib diisi' : null,
              ).animate().fadeIn(duration: 300.ms, delay: 450.ms),

              const SizedBox(height: 16),

              // Role
              DropdownButtonFormField<String>(
                initialValue: _selectedRole,
                items: _roles.map((role) {
                  return DropdownMenuItem(value: role, child: Text(role));
                }).toList(),
                onChanged: (v) => setState(() => _selectedRole = v!),
                decoration: const InputDecoration(labelText: 'Role'),
                style: const TextStyle(color: AppColors.textPrimary),
              ).animate().fadeIn(duration: 300.ms, delay: 500.ms),

              const SizedBox(height: 24),

              CustomButton(
                    label: 'Daftar',
                    isLoading: _isLoading,
                    onPressed: _register,
                    backgroundColor: AppColors.primary,
                    icon: Icons.person_add,
                  )
                  .animate()
                  .fadeIn(duration: 300.ms, delay: 550.ms)
                  .scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1, 1),
                  ),

              const SizedBox(height: 16),

              // ✅ DIVIDER "ATAU"
              Row(
                children: [
                  const Expanded(
                    child: Divider(color: Colors.grey, thickness: 0.5),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'ATAU',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Divider(color: Colors.grey, thickness: 0.5),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ✅ TOMBOL DAFTAR DENGAN GOOGLE
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: _isGoogleLoading ? null : _registerWithGoogle,
                  icon: _isGoogleLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : Image.asset(
                          'assets/images/google_logo.png',
                          height: 24,
                          width: 24,
                        ),
                  label: Text(
                    _isGoogleLoading ? 'Memproses...' : 'Daftar dengan Google',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sudah punya akun?'),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 300.ms, delay: 600.ms),
            ],
          ),
        ),
      ),
    );
  }
}
