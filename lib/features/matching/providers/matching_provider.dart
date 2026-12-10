import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/matching_model.dart';
import '../repositories/matching_repository.dart';
import '../services/matching_service.dart';

// Repository provider
final matchingRepositoryProvider = Provider<MatchingRepository>((ref) {
  return MatchingRepository(MatchingService());
});

// List matching (tanpa pagination manual, menggunakan FutureProvider)
final matchingListProvider = FutureProvider<List<MatchingModel>>((ref) async {
  final repo = ref.read(matchingRepositoryProvider);
  return await repo.getMatching();
});

// Detail matching
final matchingDetailProvider = FutureProvider.family<MatchingModel, int>((
  ref,
  id,
) async {
  final repo = ref.read(matchingRepositoryProvider);
  return await repo.getMatchingDetail(id);
});

// StateNotifier untuk operasi generate, approve, reject
final matchingActionProvider =
    StateNotifierProvider<MatchingActionNotifier, MatchingActionState>((ref) {
      final repo = ref.read(matchingRepositoryProvider);
      return MatchingActionNotifier(repo);
    });

class MatchingActionState {
  final bool isLoading;
  final String? errorMessage;

  const MatchingActionState({this.isLoading = false, this.errorMessage});

  MatchingActionState copyWith({bool? isLoading, String? errorMessage}) {
    return MatchingActionState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class MatchingActionNotifier extends StateNotifier<MatchingActionState> {
  final MatchingRepository repository;

  MatchingActionNotifier(this.repository) : super(const MatchingActionState());

  Future<void> generateMatching(VoidCallback onSuccess) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.generateMatching();
      state = state.copyWith(isLoading: false);
      onSuccess();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> approveMatching(int id, VoidCallback onSuccess) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.approveMatching(id);
      state = state.copyWith(isLoading: false);
      onSuccess();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> rejectMatching(int id, VoidCallback onSuccess) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.rejectMatching(id);
      state = state.copyWith(isLoading: false);
      onSuccess();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }
}
