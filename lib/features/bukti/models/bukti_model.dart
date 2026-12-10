class BuktiModel {
  final int id;
  final int distribusiId;
  final String fotoBukti;
  final String fotoUrl;
  final String namaPenerima;
  final String? catatan;
  final DateTime waktuSerahTerima;
  final String qrToken;
  final DateTime createdAt;
  final DateTime updatedAt;

  BuktiModel({
    required this.id,
    required this.distribusiId,
    required this.fotoBukti,
    required this.fotoUrl,
    required this.namaPenerima,
    this.catatan,
    required this.waktuSerahTerima,
    required this.qrToken,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BuktiModel.fromJson(Map<String, dynamic> json) {
    return BuktiModel(
      id: json['id'],
      distribusiId: json['distribusi_id'],
      fotoBukti: json['foto_bukti'] ?? '',
      fotoUrl: json['foto_url'] ?? '',
      namaPenerima: json['nama_penerima'] ?? '',
      catatan: json['catatan'],
      waktuSerahTerima: DateTime.parse(json['waktu_serah_terima']),
      qrToken: json['qr_token'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
