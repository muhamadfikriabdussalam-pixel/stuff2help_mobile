import '../core/utils/url_helper.dart';

class UserModel {
  final int id;
  final String nama;
  final String username;
  final String email;
  final String? emailVerifiedAt;
  final String role;
  final bool isVerified;
  final int poin;
  final double rating;
  final String? noHp;
  final String? alamat;
  final String? kota;
  final String? fotoProfil;

  UserModel({
    required this.id,
    required this.nama,
    required this.username,
    required this.email,
    this.emailVerifiedAt,
    required this.role,
    required this.isVerified,
    required this.poin,
    required this.rating,
    this.noHp,
    this.alamat,
    this.kota,
    this.fotoProfil,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawVerified = json['is_verified'];
    final isVerified =
        rawVerified == true || rawVerified == 1 || rawVerified == '1';

    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? int.tryParse('${json['id']}') ?? 0,
      nama: json['nama']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      emailVerifiedAt: json['email_verified_at']?.toString(),
      role: json['role']?.toString() ?? '',
      isVerified: isVerified,
      poin: (json['poin'] as num?)?.toInt() ??
          int.tryParse('${json['poin']}') ??
          0,
      rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
      noHp: json['no_hp']?.toString(),
      alamat: json['alamat']?.toString(),
      kota: json['kota']?.toString(),
      fotoProfil: UrlHelper.resolveImageUrl(json['foto_profil']?.toString()),
    );
  }

  UserModel copyWith({
    int? id,
    String? nama,
    String? username,
    String? email,
    String? emailVerifiedAt,
    String? role,
    bool? isVerified,
    int? poin,
    double? rating,
    String? noHp,
    String? alamat,
    String? kota,
    String? fotoProfil,
  }) {
    return UserModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      username: username ?? this.username,
      email: email ?? this.email,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      poin: poin ?? this.poin,
      rating: rating ?? this.rating,
      noHp: noHp ?? this.noHp,
      alamat: alamat ?? this.alamat,
      kota: kota ?? this.kota,
      fotoProfil: fotoProfil ?? this.fotoProfil,
    );
  }
}
