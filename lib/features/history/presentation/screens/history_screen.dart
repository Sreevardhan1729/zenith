import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../home/data/models/assignment_model.dart';
import '../../../home/providers/today_problems_provider.dart';

final historyProvider =
    FutureProvider.family<List<AssignmentModel>, int>((ref, page) async {
  final repository = ref.watch(assignmentRepositoryProvider);
  return repository.getHistory(page: page);
});

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider(1));

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (assignments) {
          if (assignments.isEmpty) {
            return const Center(
              child: Text('No history yet. Solve your first problem!'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: assignments.length,
            itemBuilder: (context, index) {
              final a = assignments[index];
              return ListTile(
                leading: _statusIcon(a.status),
                title: Text(a.problem.title),
                subtitle: Text(a.assignedDate),
                trailing: _difficultyBadge(a.problem.difficulty),
              );
            },
          );
        },
      ),
    );
  }

  Widget _statusIcon(String status) {
    switch (status) {
      case 'solved':
        return const Icon(Icons.check_circle, color: AppColors.secondary);
      case 'skipped':
        return const Icon(Icons.skip_next, color: AppColors.textSecondary);
      case 'carried_over':
        return const Icon(Icons.forward, color: AppColors.warning);
      default:
        return const Icon(Icons.radio_button_unchecked, color: AppColors.primary);
    }
  }

  Widget _difficultyBadge(String difficulty) {
    Color color;
    switch (difficulty) {
      case 'Easy':
        color = AppColors.easy;
        break;
      case 'Medium':
        color = AppColors.medium;
        break;
      default:
        color = AppColors.hard;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        difficulty,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
