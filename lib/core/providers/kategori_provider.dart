import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/dio_client.dart';

class KategoriModel {
  final int id;
  final String namaKategori;
  final String? deskripsi;

  const KategoriModel({
    required this.id,
    required this.namaKategori,
    this.deskripsi,
  });

  factory KategoriModel.fromJson(Map<String, dynamic> json) {
    return KategoriModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      namaKategori: json['nama_kategori']?.toString() ?? 'Lainnya',
      deskripsi: json['deskripsi']?.toString(),
    );
  }

  IconData get icon {
    final lower = namaKategori.toLowerCase();
    if (lower.contains('pakaian') || lower.contains('sandang')) {
      return Icons.checkroom_rounded;
    }
    if (lower.contains('buku') || lower.contains('tulis')) {
      return Icons.menu_book_rounded;
    }
    if (lower.contains('elektronik')) {
      return Icons.devices_rounded;
    }
    if (lower.contains('sembako') || lower.contains('makan')) {
      return Icons.fastfood_rounded;
    }
    if (lower.contains('kesehatan') || lower.contains('bayi')) {
      return Icons.medical_services_rounded;
    }
    return Icons.category_rounded;
  }
}

const List<KategoriModel> defaultKategoriFallback = [
  KategoriModel(id: 1, namaKategori: 'Pakaian'),
  KategoriModel(id: 2, namaKategori: 'Buku'),
  KategoriModel(id: 3, namaKategori: 'Elektronik'),
];

final kategoriListProvider = FutureProvider<List<KategoriModel>>((ref) async {
  try {
    final response = await DioClient.dio.get('/kategori');
    final list = response.data['data'];
    if (list is List && list.isNotEmpty) {
      return list
          .map((e) => KategoriModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
  } catch (_) {}
  return defaultKategoriFallback;
});
