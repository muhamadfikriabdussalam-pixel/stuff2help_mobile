import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bukti_model.dart';
import '../repositories/bukti_repository.dart';
import '../services/bukti_service.dart';
import '../../distribusi/providers/distribusi_provider.dart';
import '../../tracking/providers/tracking_provider.dart';

final buktiRepositoryProvider = Provider<BuktiRepository>((ref) {
  return BuktiRepository(BuktiService());
});

final buktiByDistribusiProvider = FutureProvider.family<BuktiModel?, int>((
  ref,
  distribusiId,
) async {
  try {
    final repo = ref.read(buktiRepositoryProvider);
    return await repo.getBuktiByDistribusi(distribusiId);
  } catch (_) {
    return null;
  }
});

final buktiActionProvider = Provider<BuktiActionNotifier>((ref) {
  return BuktiActionNotifier(ref);
});

class BuktiActionNotifier {
  final Ref ref;
  BuktiActionNotifier(this.ref);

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
    final repo = ref.read(buktiRepositoryProvider);
    final result = await repo.uploadBukti(
      distribusiId: distribusiId,
      fotoFile: fotoFile,
      fotoBytes: fotoBytes,
      fotoMimeType: fotoMimeType,
      fotoFilename: fotoFilename,
      namaPenerima: namaPenerima,
      waktuSerahTerima: waktuSerahTerima,
      catatan: catatan,
    );
    ref.invalidate(buktiByDistribusiProvider(distribusiId));
    ref.invalidate(distribusiDetailProvider(distribusiId));
    ref.invalidate(distribusiListProvider);
    ref.invalidate(driverDistribusiProvider);
    return result;
  }
}
