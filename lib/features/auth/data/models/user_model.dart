class UserModel {
  final String id;
  final String email;
  final String? leetcodeUsername;
  final bool leetcodeVerified;
  final UserSettings settings;
  final String reminderTemplate;
  final List<String> customReminderTimes;
  final bool onboardingComplete;
  final int streakCurrent;
  final int streakLongest;
  final String? lastActiveDate;

  UserModel({
    required this.id,
    required this.email,
    this.leetcodeUsername,
    this.leetcodeVerified = false,
    required this.settings,
    this.reminderTemplate = 'moderate',
    this.customReminderTimes = const [],
    this.onboardingComplete = false,
    this.streakCurrent = 0,
    this.streakLongest = 0,
    this.lastActiveDate,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      email: json['email'] ?? '',
      leetcodeUsername: json['leetcodeUsername'],
      leetcodeVerified: json['leetcodeVerified'] ?? false,
      settings: UserSettings.fromJson(json['settings'] ?? {}),
      reminderTemplate: json['reminderTemplate'] ?? 'moderate',
      customReminderTimes:
          List<String>.from(json['customReminderTimes'] ?? []),
      onboardingComplete: json['onboardingComplete'] ?? false,
      streakCurrent: json['streakCurrent'] ?? 0,
      streakLongest: json['streakLongest'] ?? 0,
      lastActiveDate: json['lastActiveDate'],
    );
  }
}

class UserSettings {
  final String difficulty;
  final int problemsPerDay;
  final String timezone;
  final MixRatio mixRatio;

  UserSettings({
    this.difficulty = 'Hard',
    this.problemsPerDay = 1,
    this.timezone = 'UTC',
    MixRatio? mixRatio,
  }) : mixRatio = mixRatio ?? MixRatio();

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      difficulty: json['difficulty'] ?? 'Hard',
      problemsPerDay: json['problemsPerDay'] ?? 1,
      timezone: json['timezone'] ?? 'UTC',
      mixRatio: MixRatio.fromJson(json['mixRatio'] ?? {}),
    );
  }
}

class MixRatio {
  final int easy;
  final int medium;
  final int hard;

  MixRatio({this.easy = 1, this.medium = 2, this.hard = 2});

  factory MixRatio.fromJson(Map<String, dynamic> json) {
    return MixRatio(
      easy: json['easy'] ?? 1,
      medium: json['medium'] ?? 2,
      hard: json['hard'] ?? 2,
    );
  }

  Map<String, dynamic> toJson() => {'easy': easy, 'medium': medium, 'hard': hard};
}
