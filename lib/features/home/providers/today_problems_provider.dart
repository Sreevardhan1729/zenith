import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/assignment_repository.dart';
import '../data/models/assignment_model.dart';

final assignmentRepositoryProvider = Provider<AssignmentRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AssignmentRepository(apiClient);
});

class TodayProblemsState {
  final List<AssignmentModel> assignments;
  final bool isLoading;
  final String? error;

  const TodayProblemsState({
    this.assignments = const [],
    this.isLoading = false,
    this.error,
  });

  TodayProblemsState copyWith({
    List<AssignmentModel>? assignments,
    bool? isLoading,
    String? error,
  }) {
    return TodayProblemsState(
      assignments: assignments ?? this.assignments,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TodayProblemsNotifier extends StateNotifier<TodayProblemsState> {
  final AssignmentRepository _repository;

  TodayProblemsNotifier(this._repository)
      : super(const TodayProblemsState());

  Future<void> loadToday() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      var assignments = await _repository.getToday();

      if (assignments.isEmpty) {
        assignments = await _repository.assignDaily();
      }

      state = state.copyWith(assignments: assignments, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markSolved(String assignmentId) async {
    try {
      await _repository.markSolved(assignmentId);
      await loadToday();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> markSkipped(String assignmentId) async {
    try {
      await _repository.markSkipped(assignmentId);
      await loadToday();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> carryOver(String assignmentId) async {
    try {
      await _repository.carryOver(assignmentId);
      await loadToday();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final todayProblemsProvider =
    StateNotifierProvider<TodayProblemsNotifier, TodayProblemsState>((ref) {
  final repository = ref.watch(assignmentRepositoryProvider);
  return TodayProblemsNotifier(repository);
});
