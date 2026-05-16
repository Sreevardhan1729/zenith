import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/assignment_model.dart';

class MorningCheckModal extends StatelessWidget {
  final List<AssignmentModel> unsolvedAssignments;
  final void Function(String assignmentId) onCarryOver;
  final void Function(String assignmentId) onSkip;

  const MorningCheckModal({
    super.key,
    required this.unsolvedAssignments,
    required this.onCarryOver,
    required this.onSkip,
  });

  static Future<void> show(
    BuildContext context, {
    required List<AssignmentModel> unsolvedAssignments,
    required void Function(String) onCarryOver,
    required void Function(String) onSkip,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => MorningCheckModal(
        unsolvedAssignments: unsolvedAssignments,
        onCarryOver: onCarryOver,
        onSkip: onSkip,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.4,
      maxChildSize: 0.8,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Unsolved from yesterday',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'You have ${unsolvedAssignments.length} problem(s) you didn\'t finish. What would you like to do?',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: unsolvedAssignments.length,
                  itemBuilder: (context, index) {
                    final assignment = unsolvedAssignments[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    assignment.problem.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.hard.withAlpha(25),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    assignment.problem.difficulty,
                                    style: TextStyle(
                                      color: _difficultyColor(
                                          assignment.problem.difficulty),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () {
                                      onSkip(assignment.id);
                                      if (unsolvedAssignments.length == 1) {
                                        Navigator.of(context).pop();
                                      }
                                    },
                                    child: const Text('Skip'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: FilledButton(
                                    onPressed: () {
                                      onCarryOver(assignment.id);
                                      if (unsolvedAssignments.length == 1) {
                                        Navigator.of(context).pop();
                                      }
                                    },
                                    child: const Text('Carry Over'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return AppColors.easy;
      case 'Medium':
        return AppColors.medium;
      default:
        return AppColors.hard;
    }
  }
}
