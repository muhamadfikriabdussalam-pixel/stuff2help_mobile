import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/permintaan_model.dart';
import '../repositories/permintaan_repository.dart';
import '../services/permintaan_service.dart';

// Provider untuk repository
final permintaanRepositoryProvider = Provider<PermintaanRepository>((ref) {
  return PermintaanRepository(PermintaanService());
});

// Provider list permintaan
final permintaanProvider = FutureProvider<List<PermintaanModel>>((ref) async {
  final repo = ref.read(permintaanRepositoryProvider);
  return await repo.getPermintaan();
});

// Provider detail permintaan
final permintaanDetailProvider = FutureProvider.family<PermintaanModel, int>((
  ref,
  id,
) async {
  final repo = ref.read(permintaanRepositoryProvider);
  return await repo.getDetail(id);
});

// StateNotifier untuk operasi create, update, delete
final permintaanActionProvider =
    StateNotifierProvider<PermintaanActionNotifier, PermintaanActionState>((
      ref,
    ) {
      final repo = ref.read(permintaanRepositoryProvider);
      return PermintaanActionNotifier(repo);
    });

class PermintaanActionState {
  final bool isLoading;
  final String? errorMessage;

  const PermintaanActionState({this.isLoading = false, this.errorMessage});

  PermintaanActionState copyWith({bool? isLoading, String? errorMessage}) {
    return PermintaanActionState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class PermintaanActionNotifier extends StateNotifier<PermintaanActionState> {
  final PermintaanRepository repository;

  PermintaanActionNotifier(this.repository)
    : super(const PermintaanActionState());

  Future<void> createPermintaan(
    Map<String, dynamic> data,
    VoidCallback onSuccess,
  ) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.createPermintaan(data);
      state = state.copyWith(isLoading: false);
      onSuccess();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> updatePermintaan(
    int id,
    Map<String, dynamic> data,
    VoidCallback onSuccess,
  ) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.updatePermintaan(id, data);
      state = state.copyWith(isLoading: false);
      onSuccess();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> deletePermintaan(int id, VoidCallback onSuccess) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.deletePermintaan(id);
      state = state.copyWith(isLoading: false);
      onSuccess();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }
}
