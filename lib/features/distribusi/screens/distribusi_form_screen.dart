import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/error_helper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../providers/distribusi_provider.dart';

class DistribusiFormScreen extends ConsumerStatefulWidget {
  const DistribusiFormScreen({super.key});

  @override
  ConsumerState<DistribusiFormScreen> createState() =>
      _DistribusiFormScreenState();
}

class _DistribusiFormScreenState extends ConsumerState<DistribusiFormScreen> {
  final _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> _matchings = [];
  List<Map<String, dynamic>> _drivers = [];

  Map<String, dynamic>? _selectedMatching;
  Map<String, dynamic>? _selectedDriver;

  final _jumlahCtrl = TextEditingController();
  final _pickupCtrl = TextEditingController();
  final _kirimCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  bool _loading = false;
  bool _loadingData = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _jumlahCtrl.dispose();
    _pickupCtrl.dispose();
    _kirimCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loadingData = true);
    try {
      final repo = ref.read(distribusiRepositoryProvider);

      // Ambil daftar matching yang tersedia
      final allMatchings = await repo.getAvailableMatchings();

      // Ambil daftar distribusi yang sudah ada untuk filter
      final distribusiList = await ref.read(distribusiListProvider.future);

      // Buat set pasangan unik (barangId, permintaanId) dari distribusi aktif (selain Dibatalkan)
      final usedPairs = distribusiList
          .where((d) => d.status != 'Dibatalkan')
          .map((d) => "${d.barangId}_${d.permintaanId}")
          .toSet();

      // Filter matching: hanya yang belum memiliki distribusi
      final availableMatchings = allMatchings.where((m) {
        final barangId = m['barang_id'] as int?;
        final permintaanId = m['permintaan_id'] as int?;
        if (barangId == null || permintaanId == null) return false;
        final key = "${barangId}_$permintaanId";
        return !usedPairs.contains(key);
      }).toList();

      // Ambil daftar driver
      final drivers = await repo.getDrivers();

      setState(() {
        _matchings = availableMatchings;
        _drivers = drivers;
        _selectedMatching = availableMatchings.isNotEmpty
            ? availableMatchings.first
            : null;
        if (_selectedMatching != null && _jumlahCtrl.text.isEmpty) {
          _jumlahCtrl.text =
              (_selectedMatching!['jumlah_rekomendasi'] ?? '').toString();
        }
        _selectedDriver = drivers.isNotEmpty ? drivers.first : null;
        _loadingData = false;
      });
    } catch (e) {
      setState(() => _loadingData = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal load data: $e')));
      }
    }
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) ctrl.text = picked.toString().split(' ')[0];
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMatching == null || _selectedDriver == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih Matching dan Driver')),
      );
      return;
    }

    // ✅ Validasi stok dan rekomendasi matching
    final stokTersedia =
        (_selectedMatching!['barang']?['jumlah_tersedia'] as num?)?.toInt() ??
        0;
    final jumlahRekomendasi =
        (_selectedMatching!['jumlah_rekomendasi'] as num?)?.toInt() ??
        stokTersedia;
    final jumlahDisalurkan = int.tryParse(_jumlahCtrl.text) ?? 0;
    if (jumlahDisalurkan <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah harus lebih dari 0')),
      );
      return;
    }
    if (jumlahDisalurkan > jumlahRekomendasi) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Jumlah melebihi rekomendasi matching ($jumlahRekomendasi)',
          ),
        ),
      );
      return;
    }
    if (jumlahDisalurkan > stokTersedia) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Jumlah melebihi stok tersedia ($stokTersedia)'),
        ),
      );
      return;
    }

    // ✅ Validasi tanggal
    if (_pickupCtrl.text.isNotEmpty && _kirimCtrl.text.isNotEmpty) {
      try {
        final pickup = DateTime.parse(_pickupCtrl.text);
        final kirim = DateTime.parse(_kirimCtrl.text);
        if (kirim.isBefore(pickup)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tanggal pengiriman harus >= tanggal pickup'),
            ),
          );
          return;
        }
      } catch (_) {
        // Abaikan jika parsing gagal, tapi seharusnya tidak terjadi karena format sudah diatur
      }
    }

    setState(() => _loading = true);
    try {
      final data = {
        'matching_id': _selectedMatching!['id'],
        'driver_id': _selectedDriver!['id'],
        'jumlah_disalurkan': jumlahDisalurkan,
        'tanggal_pickup': _pickupCtrl.text,
        'tanggal_pengiriman': _kirimCtrl.text,
        'catatan': _catatanCtrl.text,
      };
      final notifier = ref.read(distribusiActionProvider.notifier);
      await notifier.createDistribusi(data, () {
        ref.invalidate(distribusiListProvider);
        _loadData(); // refresh dropdown
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Distribusi berhasil dibuat')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorHelper.parse(e, fallback: 'Gagal membuat distribusi')),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Tambah Distribusi'),
      body: _loadingData
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    if (_matchings.isNotEmpty)
                      DropdownButtonFormField<Map<String, dynamic>>(
                        initialValue: _selectedMatching,
                        decoration: const InputDecoration(
                          labelText: 'Pilih Matching',
                          border: OutlineInputBorder(),
                        ),
                        items: _matchings.map((item) {
                          final barang = item['barang'] ?? {};
                          final permintaan = item['permintaan'] ?? {};
                          return DropdownMenuItem(
                            value: item,
                            child: Text(
                              '${barang['nama_barang'] ?? 'ID:${item['id']}'} → ${permintaan['judul_permintaan'] ?? ''}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() {
                          _selectedMatching = value;
                          if (value != null) {
                            _jumlahCtrl.text =
                                (value['jumlah_rekomendasi'] ?? '').toString();
                          }
                        }),
                        validator: (v) => v == null ? 'Pilih Matching' : null,
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Tidak ada matching yang tersedia',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    const SizedBox(height: 16),

                    if (_drivers.isNotEmpty)
                      DropdownButtonFormField<Map<String, dynamic>>(
                        initialValue: _selectedDriver,
                        decoration: const InputDecoration(
                          labelText: 'Pilih Driver',
                          border: OutlineInputBorder(),
                        ),
                        items: _drivers.map((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(
                              item['nama'] ?? 'Driver ID: ${item['id']}',
                            ),
                          );
                        }).toList(),
                        onChanged: (value) =>
                            setState(() => _selectedDriver = value),
                        validator: (v) => v == null ? 'Pilih Driver' : null,
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Tidak ada driver tersedia',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _jumlahCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Disalurkan',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi';
                        final val = int.tryParse(v);
                        if (val == null || val <= 0) return 'Harus angka > 0';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: () => _pickDate(_pickupCtrl),
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: _pickupCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Tanggal Pickup',
                            suffixIcon: Icon(Icons.calendar_today),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              v?.isEmpty ?? true ? 'Wajib diisi' : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: () => _pickDate(_kirimCtrl),
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: _kirimCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Tanggal Pengiriman',
                            suffixIcon: Icon(Icons.calendar_today),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              v?.isEmpty ?? true ? 'Wajib diisi' : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _catatanCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Catatan',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    AppButton(
                      text: 'Simpan',
                      loading: _loading,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
