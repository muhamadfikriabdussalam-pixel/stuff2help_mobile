class TrackingModel {
  final int id;
  final int distribusiId;
  final int driverId;
  final double latitude;
  final double longitude;
  final DateTime waktuLokasi;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DriverInfo? driver;

  TrackingModel({
    required this.id,
    required this.distribusiId,
    required this.driverId,
    required this.latitude,
    required this.longitude,
    required this.waktuLokasi,
    required this.createdAt,
    required this.updatedAt,
    this.driver,
  });

  factory TrackingModel.fromJson(Map<String, dynamic> json) {
    return TrackingModel(
      id: json['id'],
      distribusiId: json['distribusi_id'],
      driverId: json['driver_id'],
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
      waktuLokasi: DateTime.parse(json['waktu_lokasi']), // UTC
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      driver: json['driver'] != null
          ? DriverInfo.fromJson(json['driver'])
          : null,
    );
  }

  // ✅ Perbaikan: konversi ke waktu lokal sebelum menampilkan jam & menit
  String get formattedTime {
    final localTime = waktuLokasi.toLocal();
    final hours = localTime.hour.toString().padLeft(2, '0');
    final minutes = localTime.minute.toString().padLeft(2, '0');
    return '$hours:$minutes';
  }

  // ✅ Perbaikan: konversi ke waktu lokal sebelum menampilkan tanggal
  String get formattedDate {
    final localTime = waktuLokasi.toLocal();
    return '${localTime.day}/${localTime.month}/${localTime.year}';
  }
}

class DriverInfo {
  final int id;
  final String nama;
  final String? username;
  final String? email;
  final String? role;
  final String? noHp;

  DriverInfo({
    required this.id,
    required this.nama,
    this.username,
    this.email,
    this.role,
    this.noHp,
  });

  factory DriverInfo.fromJson(Map<String, dynamic> json) {
    return DriverInfo(
      id: json['id'],
      nama: json['nama'] ?? '',
      username: json['username'],
      email: json['email'],
      role: json['role'],
      noHp: json['no_hp'],
    );
  }
}
