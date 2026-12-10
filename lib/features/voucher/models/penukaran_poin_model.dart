class PenukaranPoinModel {
  final int id;
  final int donaturId;
  final int voucherId;
  final int poinDigunakan;
  final String status;
  final DateTime tanggalPenukaran;
  final DateTime createdAt;
  final DateTime updatedAt;

  final VoucherMini? voucher;
  final DonaturMini? donatur; // ✅ tipe sudah didefinisikan di bawah

  PenukaranPoinModel({
    required this.id,
    required this.donaturId,
    required this.voucherId,
    required this.poinDigunakan,
    required this.status,
    required this.tanggalPenukaran,
    required this.createdAt,
    required this.updatedAt,
    this.voucher,
    this.donatur,
  });

  factory PenukaranPoinModel.fromJson(Map<String, dynamic> json) {
    return PenukaranPoinModel(
      id: json['id'],
      donaturId: json['donatur_id'],
      voucherId: json['voucher_id'],
      poinDigunakan: json['poin_digunakan'] ?? 0,
      status: json['status'] ?? '',
      tanggalPenukaran: DateTime.parse(json['tanggal_penukaran']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      voucher: json['voucher'] != null
          ? VoucherMini.fromJson(json['voucher'])
          : null,
      donatur: json['donatur'] != null
          ? DonaturMini.fromJson(json['donatur'])
          : null,
    );
  }

  String get voucherNama => voucher?.namaVoucher ?? '-';
}

class VoucherMini {
  final int id;
  final String namaVoucher;

  VoucherMini({required this.id, required this.namaVoucher});

  factory VoucherMini.fromJson(Map<String, dynamic> json) {
    return VoucherMini(id: json['id'], namaVoucher: json['nama_voucher'] ?? '');
  }
}

// ✅ Definisi DonaturMini agar error hilang
class DonaturMini {
  final int id;
  final String nama;

  DonaturMini({required this.id, required this.nama});

  factory DonaturMini.fromJson(Map<String, dynamic> json) {
    return DonaturMini(id: json['id'], nama: json['nama'] ?? '');
  }
}
