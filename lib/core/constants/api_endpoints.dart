class ApiEndpoints {
  static const String baseUrl = 'http://localhost:3000/api';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String me = '/auth/me';

  // User
  static const String profile = '/user/profile';
  static const String settings = '/user/settings';
  static const String linkLeetCode = '/user/link-leetcode';
  static const String completeOnboarding = '/user/complete-onboarding';

  // Problems
  static const String assign = '/problems/assign';
  static const String today = '/problems/today';
  static const String history = '/problems/history';
  static String solve(String id) => '/problems/$id/solve';
  static String skip(String id) => '/problems/$id/skip';
  static String carryOver(String id) => '/problems/$id/carry-over';

  // Reminders
  static const String reminderSettings = '/reminders/settings';
  static const String registerToken = '/reminders/register-token';

  // Stats
  static const String streak = '/stats/streak';
}
