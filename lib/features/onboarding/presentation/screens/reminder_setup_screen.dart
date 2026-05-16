import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../auth/data/models/user_model.dart';

class ReminderSetupScreen extends ConsumerStatefulWidget {
  const ReminderSetupScreen({super.key});

  @override
  ConsumerState<ReminderSetupScreen> createState() =>
      _ReminderSetupScreenState();
}

class _ReminderSetupScreenState extends ConsumerState<ReminderSetupScreen> {
  String _selectedTemplate = 'moderate';
  final List<String> _customTimes = [];
  bool _isSaving = false;

  final _templates = {
    'gentle': {
      'title': 'Gentle',
      'description': '2 reminders per day (9 AM, 7 PM)',
      'icon': Icons.spa,
    },
    'moderate': {
      'title': 'Moderate',
      'description': '4 reminders per day (9 AM, 12 PM, 5 PM, 9 PM)',
      'icon': Icons.balance,
    },
    'aggressive': {
      'title': 'Aggressive',
      'description': 'Every 2 hours from 8 AM to 10 PM',
      'icon': Icons.local_fire_department,
    },
    'custom': {
      'title': 'Custom',
      'description': 'Pick your own reminder times',
      'icon': Icons.tune,
    },
  };

  Future<void> _addCustomTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      final formatted =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      if (!_customTimes.contains(formatted)) {
        setState(() {
          _customTimes.add(formatted);
          _customTimes.sort();
        });
      }
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.put(ApiEndpoints.reminderSettings, data: {
        'template': _selectedTemplate,
        if (_selectedTemplate == 'custom') 'customTimes': _customTimes,
      });

      // Mark onboarding complete
      final response = await apiClient.post(ApiEndpoints.completeOnboarding);
      final updatedUser = response['data']['user'];
      ref.read(authProvider.notifier).updateUser(
        UserModel.fromJson(updatedUser),
      );

      if (mounted) context.go('/home');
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
      appBar: AppBar(title: const Text('Reminders')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How often should we remind you?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Reminders stop automatically once you solve the problem.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: [
                  ..._templates.entries.map((entry) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: _selectedTemplate == entry.key
                              ? BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 2)
                              : BorderSide.none,
                        ),
                        child: ListTile(
                          leading: Icon(entry.value['icon'] as IconData),
                          title: Text(entry.value['title'] as String),
                          subtitle: Text(entry.value['description'] as String),
                          onTap: () =>
                              setState(() => _selectedTemplate = entry.key),
                          trailing: _selectedTemplate == entry.key
                              ? Icon(Icons.check_circle,
                                  color: Theme.of(context).colorScheme.primary)
                              : null,
                        ),
                      )),
                  if (_selectedTemplate == 'custom') ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Text('Custom times:'),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _addCustomTime,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Time'),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: _customTimes
                          .map((t) => Chip(
                                label: Text(t),
                                onDeleted: () =>
                                    setState(() => _customTimes.remove(t)),
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const CircularProgressIndicator(strokeWidth: 2)
                  : const Text('Finish Setup'),
            ),
          ],
        ),
      ),
    );
  }
}
