class RatingModel {
  final int id;
  final int distribusiId;
  final int driverId;
  final int pemberiRatingId;
  final double rating; // tetap double
  final String? ulasan;
  final DateTime createdAt;
  final DateTime updatedAt;

  final DriverInfo? driver;
  final PemberiRatingInfo? pemberiRating;

  RatingModel({
    required this.id,
    required this.distribusiId,
    required this.driverId,
    required this.pemberiRatingId,
    required this.rating,
    this.ulasan,
    required this.createdAt,
    required this.updatedAt,
    this.driver,
    this.pemberiRating,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    return RatingModel(
      id: json['id'],
      distribusiId: json['distribusi_id'],
      driverId: json['driver_id'],
      pemberiRatingId: json['pemberi_rating_id'],
      rating:
          double.tryParse(json['rating'].toString()) ??
          0.0, // ✅ parse dengan aman
      ulasan: json['ulasan'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      driver: json['driver'] != null
          ? DriverInfo.fromJson(json['driver'])
          : null,
      pemberiRating: json['pemberi_rating'] != null
          ? PemberiRatingInfo.fromJson(json['pemberi_rating'])
          : null,
    );
  }

  String get driverName => driver?.nama ?? '-';
  String get pemberiRatingName => pemberiRating?.nama ?? '-';
}

class DriverInfo {
  final int id;
  final String nama;
  final double rating;

  DriverInfo({required this.id, required this.nama, required this.rating});

  factory DriverInfo.fromJson(Map<String, dynamic> json) {
    return DriverInfo(
      id: json['id'],
      nama: json['nama'] ?? '',
      rating: double.tryParse(json['rating'].toString()) ?? 0.0,
    );
  }
}

class PemberiRatingInfo {
  final int id;
  final String nama;

  PemberiRatingInfo({required this.id, required this.nama});

  factory PemberiRatingInfo.fromJson(Map<String, dynamic> json) {
    return PemberiRatingInfo(id: json['id'], nama: json['nama'] ?? '');
  }
}
