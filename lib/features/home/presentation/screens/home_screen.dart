import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/storage/cache_manager.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/notifications/notification_handler.dart';
import '../../../../core/notifications/local_reminder_scheduler.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/today_problems_provider.dart';
import '../widgets/problem_card.dart';
import '../widgets/streak_badge.dart';
import '../widgets/morning_check_modal.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final CacheManager _cacheManager = CacheManager();
  final LocalReminderScheduler _reminderScheduler = LocalReminderScheduler();
  NotificationService? _notificationService;
  bool _morningCheckShown = false;

  @override
  void initState() {
    super.initState();

    // Load problems immediately — don't block on notifications
    Future.microtask(() async {
      await _loadProblems();
      _checkMorningModal();
    });

    // Initialize notifications separately so it doesn't block problem loading
    Future.microtask(() async {
      try {
        await _initNotifications();
        NotificationHandler.handleInitialMessage();
        NotificationHandler.setupOnMessageOpenedApp();
      } catch (_) {
        // Notifications are optional, don't block the app
      }
    });
  }

  Future<void> _initNotifications() async {
    final apiClient = ref.read(apiClientProvider);
    _notificationService = NotificationService(apiClient);
    await _notificationService!.initialize();
    await _reminderScheduler.initialize();
  }

  Future<void> _loadProblems() async {
    // Auto-sync device timezone to backend
    await _syncTimezone();

    final notifier = ref.read(todayProblemsProvider.notifier);
    await notifier.loadToday();

    try {
      final state = ref.read(todayProblemsProvider);
      if (state.assignments.isNotEmpty) {
        await _cacheManager.cacheTodayAssignments(state.assignments);
        await _scheduleLocalReminders(state);
      }
    } catch (_) {
      // Cache/reminder errors shouldn't affect problem display
    }
  }

  Future<void> _syncTimezone() async {
    try {
      final ianaTimezone = _getIANATimezone();
      final authState = ref.read(authProvider);
      if (authState.user != null && authState.user!.settings.timezone != ianaTimezone) {
        final apiClient = ref.read(apiClientProvider);
        await apiClient.put(ApiEndpoints.settings, data: {'timezone': ianaTimezone});
      }
    } catch (_) {}
  }

  String _getIANATimezone() {
    final offset = DateTime.now().timeZoneOffset;
    // Map common offsets to IANA timezone names
    final hours = offset.inHours;
    final minutes = offset.inMinutes % 60;

    if (hours == 5 && minutes == 30) return 'Asia/Kolkata';
    if (hours == 0 && minutes == 0) return 'UTC';
    if (hours == -5) return 'America/New_York';
    if (hours == -6) return 'America/Chicago';
    if (hours == -7) return 'America/Denver';
    if (hours == -8) return 'America/Los_Angeles';
    if (hours == 1) return 'Europe/London';
    if (hours == 2) return 'Europe/Berlin';
    if (hours == 8) return 'Asia/Shanghai';
    if (hours == 9) return 'Asia/Tokyo';
    if (hours == 10) return 'Australia/Sydney';

    // Fallback: use offset-based timezone
    final sign = hours >= 0 ? '+' : '';
    return 'Etc/GMT$sign${-hours}';
  }

  Future<void> _scheduleLocalReminders(TodayProblemsState state) async {
    final pending = state.assignments.where((a) => a.isPending).toList();
    if (pending.isEmpty) {
      await _reminderScheduler.cancelAll();
      return;
    }

    final authState = ref.read(authProvider);
    final user = authState.user;
    if (user == null) return;

    final problemTitle = pending.first.problem.title;
    // Use device-detected timezone directly for local scheduling
    final deviceTimezone = _getIANATimezone();
    await _reminderScheduler.scheduleReminders(
      template: user.reminderTemplate,
      customTimes: user.customReminderTimes,
      timezone: deviceTimezone,
      problemTitle: problemTitle,
    );
  }

  void _checkMorningModal() {
    if (_morningCheckShown) return;

    final state = ref.read(todayProblemsProvider);
    final unsolved = state.assignments
        .where((a) => a.carriedFromDate != null && a.isPending)
        .toList();

    // If there are carried-over problems from yesterday, show the modal
    if (unsolved.isNotEmpty && mounted) {
      _morningCheckShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        MorningCheckModal.show(
          context,
          unsolvedAssignments: unsolved,
          onCarryOver: (id) =>
              ref.read(todayProblemsProvider.notifier).carryOver(id),
          onSkip: (id) =>
              ref.read(todayProblemsProvider.notifier).markSkipped(id),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayState = ref.watch(todayProblemsProvider);
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Zenith'),
        actions: [
          if (authState.user != null)
            StreakBadge(streak: authState.user!.streakCurrent),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(todayProblemsProvider.notifier).loadToday();
          final state = ref.read(todayProblemsProvider);
          if (state.assignments.isNotEmpty) {
            await _cacheManager.cacheTodayAssignments(state.assignments);
          }
        },
        child: _buildBody(todayState),
      ),
    );
  }

  Widget _buildBody(TodayProblemsState state) {
    if (state.isLoading && state.assignments.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.assignments.isEmpty) {
      return FutureBuilder(
        future: _cacheManager.getCachedTodayAssignments(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            return _buildAssignmentList(snapshot.data!);
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_off, size: 48, color: AppColors.error),
                const SizedBox(height: 16),
                const Text('Could not connect to server'),
                const SizedBox(height: 8),
                Text(
                  'Check your internet connection',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      ref.read(todayProblemsProvider.notifier).loadToday(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        },
      );
    }

    if (state.assignments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: AppColors.secondary),
            SizedBox(height: 16),
            Text('No problems assigned yet today.'),
          ],
        ),
      );
    }

    return _buildAssignmentList(state.assignments);
  }

  Widget _buildAssignmentList(List assignments) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: assignments.length,
      itemBuilder: (context, index) {
        final assignment = assignments[index];
        return ProblemCard(
          assignment: assignment,
          onSolve: () => ref
              .read(todayProblemsProvider.notifier)
              .markSolved(assignment.id),
          onSkip: () => ref
              .read(todayProblemsProvider.notifier)
              .markSkipped(assignment.id),
          onOpen: () => _openProblem(assignment.problem.leetcodeUrl),
        );
      },
    );
  }

  Future<void> _openProblem(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
