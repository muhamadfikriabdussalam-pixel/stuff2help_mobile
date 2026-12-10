import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../core/network/dio_client.dart';
import '../models/bukti_model.dart';

class BuktiService {
  Future<BuktiModel> uploadBukti({
    required int distribusiId,
    File? fotoFile,
    Uint8List? fotoBytes,
    required String fotoMimeType,
    required String fotoFilename,
    required String namaPenerima,
    required String waktuSerahTerima,
    String? catatan,
  }) async {
    // Validasi file
    if (kIsWeb) {
      if (fotoBytes == null || fotoBytes.isEmpty) {
        throw Exception('Foto belum dipilih (web)');
      }
    } else {
      if (fotoFile == null) {
        throw Exception('Foto belum dipilih (mobile)');
      }
      if (await fotoFile.length() > 5 * 1024 * 1024) {
        throw Exception('Ukuran foto melebihi 5MB');
      }
    }

    final formData = FormData();

    // Field teks
    formData.fields.addAll([
      MapEntry('distribusi_id', distribusiId.toString()),
      MapEntry('nama_penerima', namaPenerima),
      MapEntry('waktu_serah_terima', waktuSerahTerima),
      if (catatan != null && catatan.isNotEmpty) MapEntry('catatan', catatan),
    ]);

    // Tambahkan file
    if (kIsWeb) {
      // Web: kirim bytes
      formData.files.add(
        MapEntry(
          'foto_bukti',
          MultipartFile.fromBytes(
            fotoBytes!,
            filename: fotoFilename,
            contentType: DioMediaType.parse(fotoMimeType),
          ),
        ),
      );
    } else {
      // Mobile: kirim dari file
      formData.files.add(
        MapEntry(
          'foto_bukti',
          await MultipartFile.fromFile(
            fotoFile!.path,
            filename: fotoFilename,
            contentType: DioMediaType.parse(fotoMimeType),
          ),
        ),
      );
    }

    try {
      final response = await DioClient.dio.post(
        '/bukti-pengiriman',
        data: formData,
      );

      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('debug')) {
        throw Exception('Debug: ${data['debug']}');
      }

      return BuktiModel.fromJson(data['data']);
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        final errors =
            e.response?.data['errors'] ?? e.response?.data['message'];
        throw Exception('Validasi gagal: $errors');
      }
      rethrow;
    }
  }

  Future<BuktiModel> getBuktiByDistribusi(int distribusiId) async {
    final response = await DioClient.dio.get('/bukti-pengiriman/$distribusiId');
    return BuktiModel.fromJson(response.data['data']);
  }
}
