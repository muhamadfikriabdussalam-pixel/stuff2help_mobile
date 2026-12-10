class MatchingModel {
  final int id;
  final int barangId;
  final int permintaanId;
  final double skorKecocokan;
  final int jumlahRekomendasi;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Relasi (opsional, untuk ditampilkan di UI)
  final BarangRelasi? barang;
  final PermintaanRelasi? permintaan;

  // Field denormalized untuk kemudahan tampilan
  String get namaBarang => barang?.namaBarang ?? '-';
  String get judulPermintaan => permintaan?.judulPermintaan ?? '-';
  String get donaturNama => barang?.donaturNama ?? '-';
  String get penerimaNama => permintaan?.penerimaNama ?? '-';

  MatchingModel({
    required this.id,
    required this.barangId,
    required this.permintaanId,
    required this.skorKecocokan,
    required this.jumlahRekomendasi,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.barang,
    this.permintaan,
  });

  factory MatchingModel.fromJson(Map<String, dynamic> json) {
    return MatchingModel(
      id: json['id'],
      barangId: json['barang_id'],
      permintaanId: json['permintaan_id'],
      skorKecocokan: double.tryParse(json['skor_kecocokan'].toString()) ?? 0.0,
      jumlahRekomendasi: json['jumlah_rekomendasi'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      barang: json['barang'] != null
          ? BarangRelasi.fromJson(json['barang'])
          : null,
      permintaan: json['permintaan'] != null
          ? PermintaanRelasi.fromJson(json['permintaan'])
          : null,
    );
  }
}

class BarangRelasi {
  final int id;
  final String namaBarang;
  final String? donaturNama;
  final int jumlahTersedia;
  final String kondisi;
  final String status;

  BarangRelasi({
    required this.id,
    required this.namaBarang,
    this.donaturNama,
    required this.jumlahTersedia,
    required this.kondisi,
    required this.status,
  });

  factory BarangRelasi.fromJson(Map<String, dynamic> json) {
    return BarangRelasi(
      id: json['id'],
      namaBarang: json['nama_barang'],
      donaturNama: json['donatur']?['nama'],
      jumlahTersedia: json['jumlah_tersedia'],
      kondisi: json['kondisi'],
      status: json['status'],
    );
  }
}

class PermintaanRelasi {
  final int id;
  final String judulPermintaan;
  final String? penerimaNama;
  final int jumlah;
  final int jumlahTerpenuhi;
  final String prioritas;
  final String status;

  PermintaanRelasi({
    required this.id,
    required this.judulPermintaan,
    this.penerimaNama,
    required this.jumlah,
    required this.jumlahTerpenuhi,
    required this.prioritas,
    required this.status,
  });

  factory PermintaanRelasi.fromJson(Map<String, dynamic> json) {
    return PermintaanRelasi(
      id: json['id'],
      judulPermintaan: json['judul_permintaan'],
      penerimaNama: json['penerima']?['nama'],
      jumlah: json['jumlah'],
      jumlahTerpenuhi: json['jumlah_terpenuhi'],
      prioritas: json['prioritas'],
      status: json['status'],
    );
  }
}
