import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/distribusi_model.dart';
import '../repositories/distribusi_repository.dart';
import '../services/distribusi_service.dart';

final distribusiRepositoryProvider = Provider<DistribusiRepository>((ref) {
  return DistribusiRepository(DistribusiService());
});

final distribusiListProvider = FutureProvider<List<DistribusiModel>>((
  ref,
) async {
  final repo = ref.read(distribusiRepositoryProvider);
  return await repo.getDistribusi();
});

final distribusiDetailProvider = FutureProvider.family<DistribusiModel, int>((
  ref,
  id,
) async {
  final repo = ref.read(distribusiRepositoryProvider);
  return await repo.getDistribusiDetail(id);
});

final distribusiActionProvider =
    StateNotifierProvider<DistribusiActionNotifier, DistribusiActionState>((
      ref,
    ) {
      final repo = ref.read(distribusiRepositoryProvider);
      return DistribusiActionNotifier(repo);
    });

class DistribusiActionState {
  final bool isLoading;
  final String? errorMessage;
  const DistribusiActionState({this.isLoading = false, this.errorMessage});
  DistribusiActionState copyWith({bool? isLoading, String? errorMessage}) =>
      DistribusiActionState(
        isLoading: isLoading ?? this.isLoading,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}

class DistribusiActionNotifier extends StateNotifier<DistribusiActionState> {
  final DistribusiRepository repository;
  DistribusiActionNotifier(this.repository)
    : super(const DistribusiActionState());

  Future<void> createDistribusi(
    Map<String, dynamic> data,
    VoidCallback onSuccess,
  ) async {
    state = state.copyWith(isLoading: true);
    try {
      await repository.createDistribusi(data);
      state = state.copyWith(isLoading: false);
      onSuccess();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> updateDistribusi(
    int id,
    Map<String, dynamic> data,
    VoidCallback onSuccess,
  ) async {
    state = state.copyWith(isLoading: true);
    try {
      await repository.updateDistribusi(id, data);
      state = state.copyWith(isLoading: false);
      onSuccess();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> deleteDistribusi(int id, VoidCallback onSuccess) async {
    state = state.copyWith(isLoading: true);
    try {
      await repository.deleteDistribusi(id);
      state = state.copyWith(isLoading: false);
      onSuccess();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }
}
