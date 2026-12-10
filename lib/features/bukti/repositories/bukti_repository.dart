import 'dart:io';
import 'dart:typed_data';
import '../models/bukti_model.dart';
import '../services/bukti_service.dart';

class BuktiRepository {
  final BuktiService service;
  BuktiRepository(this.service);

  Future<BuktiModel> uploadBukti({
    required int distribusiId,
    File? fotoFile,
    Uint8List? fotoBytes,
    required String fotoMimeType,
    required String fotoFilename,
    required String namaPenerima,
    required String waktuSerahTerima,
    String? catatan,
  }) => service.uploadBukti(
    distribusiId: distribusiId,
    fotoFile: fotoFile,
    fotoBytes: fotoBytes,
    fotoMimeType: fotoMimeType,
    fotoFilename: fotoFilename,
    namaPenerima: namaPenerima,
    waktuSerahTerima: waktuSerahTerima,
    catatan: catatan,
  );

  Future<BuktiModel> getBuktiByDistribusi(int distribusiId) =>
      service.getBuktiByDistribusi(distribusiId);
}
