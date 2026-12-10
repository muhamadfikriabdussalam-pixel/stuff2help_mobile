import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/barang_donasi_model.dart';
import '../../barang/providers/barang_provider.dart';
import '../providers/dashboard_provider.dart';

class LaporanAktivitasScreen extends ConsumerStatefulWidget {
  const LaporanAktivitasScreen({super.key});

  @override
  ConsumerState<LaporanAktivitasScreen> createState() =>
      _LaporanAktivitasScreenState();
}

class _LaporanAktivitasScreenState
    extends ConsumerState<LaporanAktivitasScreen> {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  final List<int> _years = [2024, 2025, 2026, 2027];

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
  }

  // ==================== PDF GLOBAL ====================
  Future<void> _generateAndPrintPdf(Map<String, dynamic> data) async {
    final pdf = pw.Document();
    final currentDate = DateFormat(
      'dd MMMM yyyy - HH:mm',
      'id_ID',
    ).format(DateTime.now());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'LAPORAN AKTIVITAS LOGISTIK GLOBAL',
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Pusat Kendali & Distribusi Logistics Platform',
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                    pw.Text(
                      'STATUS: AKTIF',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.green800,
                      ),
                    ),
                  ],
                ),
                pw.Divider(thickness: 1.5, color: PdfColors.grey400),
                pw.SizedBox(height: 14),
                pw.Text(
                  'Waktu Penarikan Data: $currentDate',
                  style: const pw.TextStyle(fontSize: 10),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Rincian Log Aktivitas Global:',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Table(
                  border: pw.TableBorder.all(
                    color: PdfColors.grey300,
                    width: 1,
                  ),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(3),
                    1: const pw.FlexColumnWidth(1.5),
                  },
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey200,
                      ),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Kategori Log Aktivitas',
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Total Entitas',
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 10,
                            ),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    _buildPdfRow(
                      'Total Pengguna Terdaftar',
                      '${data['total_user'] ?? 0} User',
                    ),
                    _buildPdfRow(
                      'Basis Data Donatur',
                      '${data['total_donatur'] ?? 0} Donatur',
                    ),
                    _buildPdfRow(
                      'Penerima Manfaat',
                      '${data['total_penerima'] ?? 0} Penerima',
                    ),
                    _buildPdfRow(
                      'Kurir / Driver Aktif',
                      '${data['total_driver'] ?? 0} Driver',
                    ),
                    _buildPdfRow(
                      'Muatan Barang Masuk',
                      '${data['total_barang'] ?? 0} Item',
                    ),
                    _buildPdfRow(
                      'Alokasi Sukses Distribusi',
                      '${data['total_distribusi'] ?? 0} Transaksi',
                    ),
                  ],
                ),
                pw.Spacer(),
                pw.Align(
                  alignment: pw.Alignment.bottomRight,
                  child: pw.Text(
                    'Dokumen ini sah diproduksi otomatis oleh Sistem Logistik.',
                    style: pw.TextStyle(
                      fontSize: 8,
                      color: PdfColors.grey600,
                      fontStyle: pw.FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name:
          'Laporan_Aktivitas_Global_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf',
    );
  }

  pw.TableRow _buildPdfRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 10),
            textAlign: pw.TextAlign.center,
          ),
        ),
      ],
    );
  }

  // ==================== PDF DONASI PER BULAN ====================
  Future<void> _generateDonasiPdf(
    List<BarangDonasi> donasiList,
    int month,
    int year,
  ) async {
    final pdf = pw.Document();
    final namaBulanString = DateFormat(
      'MMMM',
      'id_ID',
    ).format(DateTime(year, month));
    final periodeFull = DateFormat(
      'MMMM yyyy',
      'id_ID',
    ).format(DateTime(year, month));

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'LAPORAN DONASI BULANAN',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Periode: $periodeFull',
                  style: const pw.TextStyle(
                    fontSize: 11,
                    color: PdfColors.grey800,
                  ),
                ),
                pw.Divider(thickness: 1.5, color: PdfColors.grey400),
                pw.SizedBox(height: 14),
                pw.Text(
                  'Daftar Donasi Masuk:',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Table(
                  border: pw.TableBorder.all(
                    color: PdfColors.grey300,
                    width: 1,
                  ),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(2.5),
                    1: const pw.FlexColumnWidth(2),
                    2: const pw.FlexColumnWidth(1),
                    3: const pw.FlexColumnWidth(1.5),
                  },
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey200,
                      ),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(
                            'Nama Barang',
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(
                            'Donatur',
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(
                            'Jumlah',
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 10,
                            ),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text(
                            'Tanggal',
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 10,
                            ),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    ...donasiList.map((d) {
                      return pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(
                              d.namaBarang,
                              style: const pw.TextStyle(fontSize: 9),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(
                              d.donaturNama ?? '-',
                              style: const pw.TextStyle(fontSize: 9),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(
                              '${d.jumlah}',
                              style: const pw.TextStyle(fontSize: 9),
                              textAlign: pw.TextAlign.center,
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(
                              d.createdAt != null
                                  ? DateFormat(
                                      'dd/MM/yyyy',
                                    ).format(d.createdAt!)
                                  : '-',
                              style: const pw.TextStyle(fontSize: 9),
                              textAlign: pw.TextAlign.center,
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
                pw.Spacer(),
                pw.Align(
                  alignment: pw.Alignment.bottomRight,
                  child: pw.Text(
                    'Dokumen ini sah diproduksi otomatis oleh Sistem Logistik.',
                    style: pw.TextStyle(
                      fontSize: 8,
                      color: PdfColors.grey600,
                      fontStyle: pw.FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Laporan_Donasi_${namaBulanString}_$year.pdf',
    );
  }

  // ==================== UI HELPERS ====================
  Widget _buildReportRow(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonasiList(List<BarangDonasi> donasiList) {
    if (donasiList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Text(
            'Tidak ada donasi pada bulan ini.',
            style: GoogleFonts.poppins(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: donasiList.length,
      separatorBuilder: (context, index) =>
          const Divider(color: Color(0xFFF1F3F5), height: 1),
      itemBuilder: (context, index) {
        final d = donasiList[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            d.namaBarang,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Text(
            'Donatur: ${d.donaturNama ?? '-'} | Jml: ${d.jumlah}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          trailing: Text(
            d.createdAt != null
                ? DateFormat('dd/MM/yyyy').format(d.createdAt!)
                : '-',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        );
      },
    );
  }

  // ==================== BUILD ====================
  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(adminDashboardProvider);
    final currentDate = DateFormat(
      'dd MMMM yyyy - HH:mm',
      'id_ID',
    ).format(DateTime.now());
    final donasiAsync = ref.watch(
      donasiPerBulanProvider((month: _selectedMonth, year: _selectedYear)),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Laporan Aktivitas',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => context.pop(),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.picture_as_pdf_rounded,
              color: AppColors.primary,
            ),
            onSelected: (value) {
              if (value == 'global') {
                dashboard.maybeWhen(
                  data: (data) => _generateAndPrintPdf(data),
                  orElse: () => {}, // ✅ Perbaiki: tidak pakai ScopedReader
                );
              } else if (value == 'bulanan') {
                donasiAsync.maybeWhen(
                  data: (list) => list.isNotEmpty
                      ? _generateDonasiPdf(list, _selectedMonth, _selectedYear)
                      : null,
                  orElse: () => null,
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'global',
                child: Row(
                  children: [
                    Icon(
                      Icons.analytics_rounded,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text('Cetak Laporan Global'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'bulanan',
                enabled: donasiAsync.maybeWhen(
                  data: (list) => list.isNotEmpty,
                  orElse: () => false,
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      color: Colors.blue,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text('Cetak Donasi Bulanan'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: dashboard.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, s) =>
            Center(child: Text(e.toString(), style: GoogleFonts.poppins())),
        data: (data) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Card Ringkasan ---
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFF14451C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ringkasan Manifes Sistem',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'LOGISTIK AKTIF',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Divider(
                        color: Colors.white24,
                        height: 24,
                        thickness: 1,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Waktu Penarikan Data:',
                            style: GoogleFonts.poppins(
                              color: Colors.white60,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            currentDate,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // --- Rincian Log Global ---
                Text(
                  'Rincian Log Aktivitas Global',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFE9ECEF),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildReportRow(
                        'Total Pengguna Terdaftar',
                        '${data['total_user'] ?? 0} User',
                        Icons.people_alt_rounded,
                        Colors.blue,
                      ),
                      const Divider(color: Color(0xFFF1F3F5), thickness: 1.2),
                      _buildReportRow(
                        'Basis Data Donatur',
                        '${data['total_donatur'] ?? 0} Donatur',
                        Icons.volunteer_activism_rounded,
                        Colors.pink,
                      ),
                      const Divider(color: Color(0xFFF1F3F5), thickness: 1.2),
                      _buildReportRow(
                        'Penerima Manfaat',
                        '${data['total_penerima'] ?? 0} Penerima',
                        Icons.groups_2_rounded,
                        Colors.amber,
                      ),
                      const Divider(color: Color(0xFFF1F3F5), thickness: 1.2),
                      _buildReportRow(
                        'Kurir / Driver Aktif',
                        '${data['total_driver'] ?? 0} Driver',
                        Icons.local_shipping_rounded,
                        Colors.teal,
                      ),
                      const Divider(color: Color(0xFFF1F3F5), thickness: 1.2),
                      _buildReportRow(
                        'Muatan Barang Masuk',
                        '${data['total_barang'] ?? 0} Item',
                        Icons.inventory_2_rounded,
                        Colors.purple,
                      ),
                      const Divider(color: Color(0xFFF1F3F5), thickness: 1.2),
                      _buildReportRow(
                        'Alokasi Sukses Distribusi',
                        '${data['total_distribusi'] ?? 0} Transaksi',
                        Icons.token_rounded,
                        Colors.red,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // --- Laporan Donasi Per Bulan ---
                Text(
                  'Laporan Donasi Per Bulan',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        // 👇 Tambahkan ignore untuk deprecation (masih berfungsi)
                        // ignore: deprecated_member_use
                        value: _selectedMonth,
                        items: List.generate(
                          12,
                          (i) => DropdownMenuItem(
                            value: i + 1,
                            child: Text('Bulan ${i + 1}'),
                          ),
                        ),
                        onChanged: (val) =>
                            setState(() => _selectedMonth = val!),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          labelText: 'Bulan',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        // ignore: deprecated_member_use
                        value: _selectedYear,
                        items: _years
                            .map(
                              (y) =>
                                  DropdownMenuItem(value: y, child: Text('$y')),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedYear = val!),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          labelText: 'Tahun',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        ref.invalidate(
                          donasiPerBulanProvider((
                            month: _selectedMonth,
                            year: _selectedYear,
                          )),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cari',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                donasiAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (e, s) => Center(
                    child: Text(
                      'Gagal memuat data: $e',
                      style: GoogleFonts.poppins(
                        color: Colors.red,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  data: (donasiList) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE9ECEF)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Daftar Log Donasi',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (donasiList.isNotEmpty)
                                Text(
                                  '${donasiList.length} item',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildDonasiList(donasiList),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
