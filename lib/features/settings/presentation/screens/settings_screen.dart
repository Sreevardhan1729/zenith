import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          if (user != null) ...[
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(user.email),
              subtitle: user.leetcodeUsername != null
                  ? Text('LeetCode: ${user.leetcodeUsername}')
                  : const Text('LeetCode not linked'),
            ),
            const Divider(),
          ],
          ListTile(
            leading: const Icon(Icons.fitness_center),
            title: const Text('Difficulty'),
            subtitle: Text(user?.settings.difficulty ?? 'Hard'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/difficulty'),
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Reminders'),
            subtitle: Text(user?.reminderTemplate ?? 'moderate'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/reminders'),
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Timezone'),
            subtitle: Text(user?.settings.timezone ?? 'UTC'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
    );
  }
}
