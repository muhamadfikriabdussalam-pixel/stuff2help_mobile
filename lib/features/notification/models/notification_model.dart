class NotificationModel {
  final int id;
  final int userId;
  final String judul;
  final String pesan;
  final bool dibaca;
  final DateTime? dibacaPada;
  final DateTime createdAt;
  final DateTime updatedAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.judul,
    required this.pesan,
    required this.dibaca,
    this.dibacaPada,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawDibaca = json['dibaca'];
    final dibaca = rawDibaca == true || rawDibaca == 1 || rawDibaca == '1';
    return NotificationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      judul: json['judul']?.toString() ?? '',
      pesan: json['pesan']?.toString() ?? '',
      dibaca: dibaca,
      dibacaPada: json['dibaca_pada'] != null
          ? DateTime.tryParse(json['dibaca_pada'].toString())
          : null,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    if (diff.inDays > 0) {
      return '${diff.inDays} hari lalu';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} jam lalu';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes} menit lalu';
    } else {
      return 'Baru saja';
    }
  }
}
