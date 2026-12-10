class DriverDistribusi {
  final int id;
  final String status;
  final String tanggalPickup;
  final String tanggalPengiriman;
  final int jumlahDisalurkan;
  final String? catatan;
  final BarangMini? barang;
  final PermintaanMini? permintaan;
  final DriverMini? driver;
  final AdminMini? admin;

  DriverDistribusi({
    required this.id,
    required this.status,
    required this.tanggalPickup,
    required this.tanggalPengiriman,
    required this.jumlahDisalurkan,
    this.catatan,
    this.barang,
    this.permintaan,
    this.driver,
    this.admin,
  });

  factory DriverDistribusi.fromJson(Map<String, dynamic> json) {
    return DriverDistribusi(
      id: json['id'] ?? 0, // Diberi fallback aman
      status: json['status'] ?? '',
      tanggalPickup: json['tanggal_pickup'] ?? '',
      tanggalPengiriman: json['tanggal_pengiriman'] ?? '',
      jumlahDisalurkan: json['jumlah_disalurkan'] ?? 0,
      catatan: json['catatan'],
      barang: json['barang'] != null && json['barang'] is Map<String, dynamic>
          ? BarangMini.fromJson(json['barang'])
          : null,
      permintaan:
          json['permintaan'] != null &&
              json['permintaan'] is Map<String, dynamic>
          ? PermintaanMini.fromJson(json['permintaan'])
          : null,
      driver: json['driver'] != null && json['driver'] is Map<String, dynamic>
          ? DriverMini.fromJson(json['driver'])
          : null,
      admin: json['admin'] != null && json['admin'] is Map<String, dynamic>
          ? AdminMini.fromJson(json['admin'])
          : null,
    );
  }

  String get namaBarang => barang?.namaBarang ?? '-';
  String get judulPermintaan => permintaan?.judulPermintaan ?? '-';
  String get namaDriver => driver?.nama ?? '-';
}

class BarangMini {
  final int id;
  final String namaBarang;
  final int jumlah;

  BarangMini({
    required this.id,
    required this.namaBarang,
    required this.jumlah,
  });

  factory BarangMini.fromJson(Map<String, dynamic> json) {
    return BarangMini(
      id: json['id'] ?? 0, // Diproteksi jika id kosong
      namaBarang:
          json['nama_barang'] ??
          json['nama'] ??
          '', // Fallback alternatif nama field
      jumlah: json['jumlah'] ?? json['kuantitas'] ?? 0,
    );
  }
}

class PermintaanMini {
  final int id;
  final String judulPermintaan;
  final int jumlah;

  PermintaanMini({
    required this.id,
    required this.judulPermintaan,
    required this.jumlah,
  });

  factory PermintaanMini.fromJson(Map<String, dynamic> json) {
    return PermintaanMini(
      id: json['id'] ?? 0, // Diproteksi jika id kosong
      judulPermintaan: json['judul_permintaan'] ?? json['judul'] ?? '',
      jumlah: json['jumlah'] ?? 0,
    );
  }
}

class DriverMini {
  final int id;
  final String nama;

  DriverMini({required this.id, required this.nama});

  factory DriverMini.fromJson(Map<String, dynamic> json) {
    return DriverMini(
      id: json['id'] ?? 0,
      nama: json['nama'] ?? json['username'] ?? '',
    );
  }
}

class AdminMini {
  final int id;
  final String nama;

  AdminMini({required this.id, required this.nama});

  factory AdminMini.fromJson(Map<String, dynamic> json) {
    return AdminMini(id: json['id'] ?? 0, nama: json['nama'] ?? '');
  }
}
