import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../auth/providers/auth_provider.dart';

class DifficultyPickerScreen extends ConsumerStatefulWidget {
  const DifficultyPickerScreen({super.key});

  @override
  ConsumerState<DifficultyPickerScreen> createState() =>
      _DifficultyPickerScreenState();
}

class _DifficultyPickerScreenState
    extends ConsumerState<DifficultyPickerScreen> {
  String _selectedDifficulty = 'Hard';
  int _problemsPerDay = 1;
  bool _isSaving = false;

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.put(ApiEndpoints.settings, data: {
        'difficulty': _selectedDifficulty,
        'problemsPerDay': _problemsPerDay,
      });
      if (mounted) context.go('/onboarding/reminders');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Difficulty')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose your challenge level',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 32),
            ...['Easy', 'Medium', 'Hard', 'Mixed'].map((d) => RadioListTile<String>(
                  title: Text(d),
                  subtitle: Text(_difficultyDescription(d)),
                  value: d,
                  groupValue: _selectedDifficulty,
                  activeColor: _difficultyColor(d),
                  onChanged: (v) => setState(() => _selectedDifficulty = v!),
                )),
            const SizedBox(height: 24),
            Text('Problems per day: $_problemsPerDay',
                style: Theme.of(context).textTheme.titleMedium),
            Slider(
              value: _problemsPerDay.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_problemsPerDay',
              onChanged: (v) => setState(() => _problemsPerDay = v.round()),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const CircularProgressIndicator(strokeWidth: 2)
                  : const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  String _difficultyDescription(String d) {
    switch (d) {
      case 'Easy':
        return 'Build confidence with fundamentals';
      case 'Medium':
        return 'Balanced challenge for interviews';
      case 'Hard':
        return 'Push your limits every day';
      case 'Mixed':
        return 'Random mix of all difficulties';
      default:
        return '';
    }
  }

  Color _difficultyColor(String d) {
    switch (d) {
      case 'Easy':
        return AppColors.easy;
      case 'Medium':
        return AppColors.medium;
      case 'Hard':
        return AppColors.hard;
      default:
        return AppColors.primary;
    }
  }
}
