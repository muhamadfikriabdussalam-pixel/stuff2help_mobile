import '../features/distribusi/models/distribusi_model.dart'; // ✅ Import DistribusiModel

class BarangDonasi {
  final int id;
  final int kategoriId;
  final String namaBarang;
  final String? deskripsi;
  final String? fotoUrl;
  final int jumlah;
  final int jumlahTersedia;
  final int jumlahTerdistribusi;
  final String kondisi;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Relasi opsional
  final String? kategoriNama;
  final String? donaturNama;

  // ✅ Relasi ke distribusi (one-to-many)
  final List<DistribusiModel>? distribusi;

  BarangDonasi({
    required this.id,
    required this.kategoriId,
    required this.namaBarang,
    this.deskripsi,
    this.fotoUrl,
    required this.jumlah,
    required this.jumlahTersedia,
    required this.jumlahTerdistribusi,
    required this.kondisi,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.kategoriNama,
    this.donaturNama,
    this.distribusi, // ✅
  });

  factory BarangDonasi.fromJson(Map<String, dynamic> json) {
    final kategori = json['kategori'];
    final donatur = json['donatur'];

    return BarangDonasi(
      id: json['id'],
      kategoriId: json['kategori_id'],
      namaBarang: json['nama_barang'],
      deskripsi: json['deskripsi'],
      fotoUrl: json['foto_url'],
      jumlah: json['jumlah'],
      jumlahTersedia: json['jumlah_tersedia'],
      jumlahTerdistribusi: json['jumlah_terdistribusi'],
      kondisi: json['kondisi'],
      status: json['status'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      kategoriNama: kategori != null ? kategori['nama_kategori'] : null,
      donaturNama: donatur != null ? donatur['nama'] : null,
      // ✅ Parse relasi distribusi
      distribusi: json['distribusi'] != null
          ? (json['distribusi'] as List)
                .map((e) => DistribusiModel.fromJson(e))
                .toList()
          : null,
    );
  }

  // ✅ Getter yang diperbaiki: Dijamin anti-salah ambil data meskipun urutan API terbalik
  int? get latestDistribusiId {
    if (distribusi == null || distribusi!.isEmpty) return null;

    // Gandakan list sementara agar tidak merusak urutan state asli UI, lalu urutkan berdasarkan ID ascending
    final sortedDistribusi = List<DistribusiModel>.from(distribusi!)
      ..sort((a, b) => a.id.compareTo(b.id));

    // Elemen terakhir (.last) dipastikan memiliki ID distribusi terbesar/terbaru
    return sortedDistribusi.last.id;
  }
}
