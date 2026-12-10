import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../models/voucher_model.dart';
import '../providers/voucher_provider.dart';

class VoucherFormScreen extends ConsumerStatefulWidget {
  final VoucherModel? voucher;

  const VoucherFormScreen({super.key, this.voucher});

  @override
  ConsumerState<VoucherFormScreen> createState() => _VoucherFormScreenState();
}

class _VoucherFormScreenState extends ConsumerState<VoucherFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _poinCtrl = TextEditingController();
  final _stokCtrl = TextEditingController();

  bool _isActive = true;
  bool _isLoading = false;

  // Tema Warna Konsisten Sesuai Gambar Admin Utama
  static const _primaryGreen = Color(0xFF14532D);
  static const _accentGreenBg = Color(0xFFE8F5E9);

  @override
  void initState() {
    super.initState();
    if (widget.voucher != null) {
      _namaCtrl.text = widget.voucher!.namaVoucher;
      _deskripsiCtrl.text = widget.voucher!.deskripsi ?? '';
      _poinCtrl.text = widget.voucher!.poinDibutuhkan.toString();
      _stokCtrl.text = widget.voucher!.stok.toString();
      _isActive = widget.voucher!.status == 'Aktif';
    }

    // Listener untuk memperbarui Live Card Preview secara real-time saat Admin mengetik
    _namaCtrl.addListener(() => setState(() {}));
    _deskripsiCtrl.addListener(() => setState(() {}));
    _poinCtrl.addListener(() => setState(() {}));
    _stokCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _deskripsiCtrl.dispose();
    _poinCtrl.dispose();
    _stokCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final data = {
        'nama_voucher': _namaCtrl.text.trim(),
        'deskripsi': _deskripsiCtrl.text.trim(),
        'poin_dibutuhkan': int.parse(_poinCtrl.text),
        'stok': int.parse(_stokCtrl.text),
        'status': _isActive ? 'Aktif' : 'Nonaktif',
      };

      final action = ref.read(voucherActionProvider);
      if (widget.voucher != null) {
        await action.updateVoucher(widget.voucher!.id, data);
      } else {
        await action.createVoucher(data);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Voucher berhasil disimpan'),
          backgroundColor: _primaryGreen,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- WIDGET: LIVE VOUCHER CARD PREVIEW (Inspirasi: Sistem FinTech DANA & OVO) ---
  Widget _buildLivePreviewCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _isActive
              ? [_primaryGreen, const Color(0xFF1B5E20)]
              : [Colors.grey.shade600, Colors.grey.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Aksen Dekoratif Lingkaran Khas E-Voucher
          Positioned(
            right: -20,
            top: -20,
            child: CircleAvatar(
              radius: 60,
              backgroundColor: Colors.white.withAlpha(15),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.confirmation_number_rounded,
                          color: Colors.white70,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'LIVE PREVIEW VOUCHER',
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _isActive
                            ? Colors.green.shade800
                            : Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _isActive ? 'AKTIF' : 'NONAKTIF',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  _namaCtrl.text.isEmpty ? 'Nama Voucher Baru' : _namaCtrl.text,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  _deskripsiCtrl.text.isEmpty
                      ? 'Keterangan deskripsi voucher...'
                      : _deskripsiCtrl.text,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Colors.white24, height: 1),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Poin Dibutuhkan',
                          style: GoogleFonts.poppins(
                            color: Colors.white60,
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          _poinCtrl.text.isEmpty
                              ? '0 Poin'
                              : '${_poinCtrl.text} Poin',
                          style: GoogleFonts.poppins(
                            color: Colors.yellowAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Sisa Stok',
                          style: GoogleFonts.poppins(
                            color: Colors.white60,
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          _stokCtrl.text.isEmpty
                              ? '0 Unit'
                              : '${_stokCtrl.text} Unit',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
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
    );
  }

  // --- WIDGET DEKORASI INPUT FIELD MODERN (Inspirasi: Tokopedia Design System) ---
  InputDecoration _buildModernInputDecoration({
    required String label,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: Colors.grey.shade600,
      ),
      prefixIcon: Icon(prefixIcon, color: _primaryGreen, size: 20),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.voucher != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: CustomAppBar(title: isEdit ? 'Edit Voucher' : 'Tambah Voucher'),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // 1. Live Interactive Card Preview
              _buildLivePreviewCard(),
              const SizedBox(height: 24),

              Text(
                'Atur Informasi Voucher',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),

              // 2. Form Input Section yang Terkelompok Rapih
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE9ECEF)),
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _namaCtrl,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: _buildModernInputDecoration(
                        label: 'Nama Voucher',
                        prefixIcon: Icons.card_giftcard_rounded,
                      ),
                      validator: (v) => v?.isEmpty ?? true
                          ? 'Nama voucher wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _deskripsiCtrl,
                      maxLines: 3,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: _buildModernInputDecoration(
                        label: 'Deskripsi Singkat',
                        prefixIcon: Icons.description_outlined,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _poinCtrl,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: _buildModernInputDecoration(
                        label: 'Poin yang Dibutuhkan',
                        prefixIcon: Icons.stars_rounded,
                      ),
                      validator: (v) {
                        if (v?.isEmpty ?? true) {
                          return 'Jumlah penukaran poin wajib diisi';
                        }
                        final val = int.tryParse(v!);
                        if (val == null || val <= 0) {
                          return 'Masukkan nominal angka > 0';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _stokCtrl,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: _buildModernInputDecoration(
                        label: 'Ketersediaan Stok',
                        prefixIcon: Icons.inventory_2_outlined,
                      ),
                      validator: (v) {
                        if (v?.isEmpty ?? true) {
                          return 'Stok unit barang wajib diisi';
                        }
                        final val = int.tryParse(v!);
                        if (val == null || val < 0) {
                          return 'Masukkan jumlah angka >= 0';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // Switch status ketersediaan
                    SwitchListTile(
                      activeThumbColor: _primaryGreen,
                      activeTrackColor: _accentGreenBg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: Text(
                        'Status Visibilitas Voucher',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        'Tampilkan voucher ke penukaran Donatur',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                      value: _isActive,
                      onChanged: (v) => setState(() => _isActive = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // 3. Tombol Eksekusi Akhir (AppButton Bawaan Tetap Dipertahankan)
              AppButton(
                text: isEdit
                    ? 'Perbarui Data Voucher'
                    : 'Simpan & Publikasikan',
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
