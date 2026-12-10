class DistribusiModel {
  final int id;
  final int barangId;
  final int permintaanId;
  final int? driverId;
  final int? adminId;
  final String tanggalPickup;
  final String tanggalPengiriman;
  final int jumlahDisalurkan;
  final String status;
  final String? catatan;
  final int? verifiedBy;
  final String? qrVerifiedAt;
  final String? qrToken;

  final BarangRelasi? barang;
  final PermintaanRelasi? permintaan;
  final UserRelasi? driver;
  final UserRelasi? admin;

  DistribusiModel({
    required this.id,
    required this.barangId,
    required this.permintaanId,
    this.driverId,
    this.adminId,
    required this.tanggalPickup,
    required this.tanggalPengiriman,
    required this.jumlahDisalurkan,
    required this.status,
    this.catatan,
    this.verifiedBy,
    this.qrVerifiedAt,
    this.qrToken,
    this.barang,
    this.permintaan,
    this.driver,
    this.admin,
  });

  factory DistribusiModel.fromJson(Map<String, dynamic> json) {
    return DistribusiModel(
      id: json['id'],
      barangId: json['barang_id'],
      permintaanId: json['permintaan_id'],
      driverId: json['driver_id'],
      adminId: json['admin_id'],
      tanggalPickup: json['tanggal_pickup'] ?? '',
      tanggalPengiriman: json['tanggal_pengiriman'] ?? '',
      jumlahDisalurkan: json['jumlah_disalurkan'] ?? 0,
      status: json['status'] ?? '',
      catatan: json['catatan'],
      verifiedBy: json['verified_by'],
      qrVerifiedAt: json['qr_verified_at'],
      qrToken: json['qr_token'],
      barang: json['barang'] != null
          ? BarangRelasi.fromJson(json['barang'])
          : null,
      permintaan: json['permintaan'] != null
          ? PermintaanRelasi.fromJson(json['permintaan'])
          : null,
      driver: json['driver'] != null
          ? UserRelasi.fromJson(json['driver'])
          : null,
      admin: json['admin'] != null ? UserRelasi.fromJson(json['admin']) : null,
    );
  }

  String get namaBarang => barang?.namaBarang ?? '-';
  String get judulPermintaan => permintaan?.judulPermintaan ?? '-';
  String get namaDriver => driver?.nama ?? '-';
  String get namaAdmin => admin?.nama ?? '-';
}

class BarangRelasi {
  final int id;
  final String namaBarang;
  final int jumlah;
  final String kondisi;
  final String status;
  final String? fotoUrl;

  BarangRelasi({
    required this.id,
    required this.namaBarang,
    required this.jumlah,
    required this.kondisi,
    required this.status,
    this.fotoUrl,
  });

  factory BarangRelasi.fromJson(Map<String, dynamic> json) => BarangRelasi(
    id: json['id'],
    namaBarang: json['nama_barang'] ?? '',
    jumlah: json['jumlah'] ?? 0,
    kondisi: json['kondisi'] ?? '',
    status: json['status'] ?? '',
    fotoUrl: json['foto_url'],
  );
}

class PermintaanRelasi {
  final int id;
  final String judulPermintaan;
  final int jumlah;
  final String status;
  final String prioritas;

  PermintaanRelasi({
    required this.id,
    required this.judulPermintaan,
    required this.jumlah,
    required this.status,
    required this.prioritas,
  });

  factory PermintaanRelasi.fromJson(Map<String, dynamic> json) =>
      PermintaanRelasi(
        id: json['id'],
        judulPermintaan: json['judul_permintaan'] ?? '',
        jumlah: json['jumlah'] ?? 0,
        status: json['status'] ?? '',
        prioritas: json['prioritas'] ?? '',
      );
}

class UserRelasi {
  final int id;
  final String nama;
  final String? username;
  final String? email;
  final String? role;
  final String? noHp;

  UserRelasi({
    required this.id,
    required this.nama,
    this.username,
    this.email,
    this.role,
    this.noHp,
  });

  factory UserRelasi.fromJson(Map<String, dynamic> json) => UserRelasi(
    id: json['id'],
    nama: json['nama'] ?? '',
    username: json['username'],
    email: json['email'],
    role: json['role'],
    noHp: json['no_hp'],
  );
}
