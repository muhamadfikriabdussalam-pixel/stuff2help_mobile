class PermintaanModel {
  final int id;
  final int penerimaId;
  final int kategoriId;
  final String judulPermintaan;
  final int jumlah;
  final int jumlahTerpenuhi;
  final String? deskripsi;
  final String prioritas;
  final String status;
  final String? kategoriNama;
  final String? penerimaNama;
  final DateTime createdAt;
  final DateTime updatedAt;

  PermintaanModel({
    required this.id,
    required this.penerimaId,
    required this.kategoriId,
    required this.judulPermintaan,
    required this.jumlah,
    required this.jumlahTerpenuhi,
    this.deskripsi,
    required this.prioritas,
    required this.status,
    this.kategoriNama,
    this.penerimaNama,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PermintaanModel.fromJson(Map<String, dynamic> json) {
    return PermintaanModel(
      id: json['id'],
      penerimaId: json['penerima_id'],
      kategoriId: json['kategori_id'],
      judulPermintaan: json['judul_permintaan'],
      jumlah: json['jumlah'],
      jumlahTerpenuhi: json['jumlah_terpenuhi'],
      deskripsi: json['deskripsi'],
      prioritas: json['prioritas'],
      status: json['status'],
      kategoriNama: json['kategori']?['nama_kategori'],
      penerimaNama: json['penerima']?['nama'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  // Helper untuk format tanggal
  String get formattedDate =>
      "${createdAt.day}/${createdAt.month}/${createdAt.year}";
}
