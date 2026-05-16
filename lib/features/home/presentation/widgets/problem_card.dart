import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/assignment_model.dart';

class ProblemCard extends StatelessWidget {
  final AssignmentModel assignment;
  final VoidCallback onSolve;
  final VoidCallback onSkip;
  final VoidCallback onOpen;

  const ProblemCard({
    super.key,
    required this.assignment,
    required this.onSolve,
    required this.onSkip,
    required this.onOpen,
  });

  Color get _difficultyColor {
    switch (assignment.problem.difficulty) {
      case 'Easy':
        return AppColors.easy;
      case 'Medium':
        return AppColors.medium;
      case 'Hard':
        return AppColors.hard;
      default:
        return AppColors.hard;
    }
  }

  IconData get _statusIcon {
    if (assignment.isSolved) return Icons.check_circle;
    if (assignment.isSkipped) return Icons.skip_next;
    return Icons.radio_button_unchecked;
  }

  Color get _statusColor {
    if (assignment.isSolved) return AppColors.secondary;
    if (assignment.isSkipped) return AppColors.textSecondary;
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_statusIcon, color: _statusColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      assignment.problem.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: assignment.isSolved
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _difficultyColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      assignment.problem.difficulty,
                      style: TextStyle(
                        color: _difficultyColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (assignment.problem.topicTags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: assignment.problem.topicTags
                      .take(3)
                      .map((tag) => Chip(
                            label: Text(tag, style: const TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            padding: EdgeInsets.zero,
                          ))
                      .toList(),
                ),
              ],
              if (assignment.isPending) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onOpen,
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: const Text('Solve'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: onSolve,
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Done'),
                    ),
                  ],
                ),
              ],
              if (assignment.carriedFromDate != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Carried from ${ assignment.carriedFromDate}',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
