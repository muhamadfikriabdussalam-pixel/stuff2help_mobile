class RiwayatPoinModel {
  final int id;
  final int donaturId;
  final int distribusiId;
  final int jumlahPoin;
  final String? keterangan;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Relasi opsional
  final DonaturMini? donatur;
  final DistribusiMini? distribusi;

  RiwayatPoinModel({
    required this.id,
    required this.donaturId,
    required this.distribusiId,
    required this.jumlahPoin,
    this.keterangan,
    required this.createdAt,
    required this.updatedAt,
    this.donatur,
    this.distribusi,
  });

  factory RiwayatPoinModel.fromJson(Map<String, dynamic> json) {
    return RiwayatPoinModel(
      id: json['id'],
      donaturId: json['donatur_id'],
      distribusiId: json['distribusi_id'],
      jumlahPoin: json['jumlah_poin'] ?? 0,
      keterangan: json['keterangan'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      donatur: json['donatur'] != null
          ? DonaturMini.fromJson(json['donatur'])
          : null,
      distribusi: json['distribusi'] != null
          ? DistribusiMini.fromJson(json['distribusi'])
          : null,
    );
  }

  String get donaturNama => donatur?.nama ?? '-';
  String get distribusiJudul => distribusi?.judul ?? '-';
}

class DonaturMini {
  final int id;
  final String nama;

  DonaturMini({required this.id, required this.nama});

  factory DonaturMini.fromJson(Map<String, dynamic> json) {
    return DonaturMini(id: json['id'], nama: json['nama'] ?? '');
  }
}

class DistribusiMini {
  final int id;
  final String judul;
  final String status;

  DistribusiMini({required this.id, required this.judul, required this.status});

  factory DistribusiMini.fromJson(Map<String, dynamic> json) {
    return DistribusiMini(
      id: json['id'],
      judul: json['judul_permintaan'] ?? 'Distribusi #${json['id']}',
      status: json['status'] ?? '',
    );
  }
}
