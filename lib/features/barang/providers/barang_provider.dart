import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/barang_donasi_model.dart';
import '../data/barang_repository.dart';
import '../data/barang_service.dart';

final barangProvider = StateNotifierProvider<BarangNotifier, BarangState>((
  ref,
) {
  return BarangNotifier(BarangRepository(BarangService()));
});

final barangRepositoryProvider = Provider<BarangRepository>((ref) {
  return BarangRepository(BarangService());
});

final barangDetailProvider = FutureProvider.family<BarangDonasi, int>((
  ref,
  id,
) async {
  final repo = ref.read(barangRepositoryProvider);
  return await repo.getDetail(id);
});

// ✅ Provider untuk donasi per bulan (filter berdasarkan bulan & tahun)
final donasiPerBulanProvider =
    FutureProvider.family<List<BarangDonasi>, ({int month, int year})>((
      ref,
      params,
    ) async {
      final repo = ref.read(barangRepositoryProvider);
      return await repo.getBarangWithFilter(
        month: params.month,
        year: params.year,
      );
    });

class BarangState {
  final bool isLoading;
  final List<BarangDonasi> items;
  final String? errorMessage;

  const BarangState({
    this.isLoading = false,
    this.items = const [],
    this.errorMessage,
  });

  BarangState copyWith({
    bool? isLoading,
    List<BarangDonasi>? items,
    String? errorMessage,
  }) {
    return BarangState(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class BarangNotifier extends StateNotifier<BarangState> {
  final BarangRepository repository;

  BarangNotifier(this.repository) : super(const BarangState());

  Future<void> loadBarang() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final data = await repository.getBarang();
      state = state.copyWith(isLoading: false, items: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> refreshBarang() async {
    await loadBarang();
  }

  Future<void> createBarang(dynamic data) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.createBarang(data);
      await loadBarang();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> deleteBarang(int id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.deleteBarang(id);
      await loadBarang();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }
}
