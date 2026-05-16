import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../auth/providers/auth_provider.dart';

class LinkLeetCodeScreen extends ConsumerStatefulWidget {
  const LinkLeetCodeScreen({super.key});

  @override
  ConsumerState<LinkLeetCodeScreen> createState() => _LinkLeetCodeScreenState();
}

class _LinkLeetCodeScreenState extends ConsumerState<LinkLeetCodeScreen> {
  final _usernameController = TextEditingController();
  bool _isVerifying = false;
  String? _error;
  bool _verified = false;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _verifyUsername() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      setState(() => _error = 'Username is required');
      return;
    }

    setState(() {
      _isVerifying = true;
      _error = null;
    });

    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.post(ApiEndpoints.linkLeetCode, data: {'username': username});
      setState(() {
        _verified = true;
        _isVerifying = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isVerifying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Link LeetCode')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connect your LeetCode account',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'We need your username to track your progress and detect when you solve problems.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            TextFormField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: 'LeetCode Username',
                prefixIcon: const Icon(Icons.person_outline),
                suffixIcon: _verified
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
              ),
              enabled: !_verified,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
            ],
            const SizedBox(height: 8),
            Text(
              'Your LeetCode profile must be public for submission tracking to work.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            if (!_verified)
              ElevatedButton(
                onPressed: _isVerifying ? null : _verifyUsername,
                child: _isVerifying
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Verify Username'),
              )
            else
              ElevatedButton(
                onPressed: () => context.go('/onboarding/difficulty'),
                child: const Text('Continue'),
              ),
          ],
        ),
      ),
    );
  }
}
