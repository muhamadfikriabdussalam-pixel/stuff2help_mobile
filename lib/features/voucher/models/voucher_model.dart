class VoucherModel {
  final int id;
  final String namaVoucher;
  final String? deskripsi;
  final int poinDibutuhkan;
  final int stok;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  VoucherModel({
    required this.id,
    required this.namaVoucher,
    this.deskripsi,
    required this.poinDibutuhkan,
    required this.stok,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    return VoucherModel(
      id: json['id'],
      namaVoucher: json['nama_voucher'] ?? '',
      deskripsi: json['deskripsi'],
      poinDibutuhkan: json['poin_dibutuhkan'] ?? 0,
      stok: json['stok'] ?? 0,
      status: json['status'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  bool get isActive => status == 'Aktif' && stok > 0;
}
