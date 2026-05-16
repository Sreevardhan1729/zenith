class AssignmentModel {
  final String id;
  final String userId;
  final ProblemModel problem;
  final String assignedDate;
  final String status;
  final DateTime? solvedAt;
  final String? solvedVia;
  final String? carriedFromDate;

  AssignmentModel({
    required this.id,
    required this.userId,
    required this.problem,
    required this.assignedDate,
    required this.status,
    this.solvedAt,
    this.solvedVia,
    this.carriedFromDate,
  });

  bool get isPending => status == 'pending';
  bool get isSolved => status == 'solved';
  bool get isSkipped => status == 'skipped';
  bool get isCarriedOver => status == 'carried_over';

  factory AssignmentModel.fromJson(Map<String, dynamic> json) {
    final problemData = json['problemId'] is Map
        ? json['problemId'] as Map<String, dynamic>
        : <String, dynamic>{};

    return AssignmentModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      problem: ProblemModel.fromJson(problemData),
      assignedDate: json['assignedDate'] ?? '',
      status: json['status'] ?? 'pending',
      solvedAt:
          json['solvedAt'] != null ? DateTime.parse(json['solvedAt']) : null,
      solvedVia: json['solvedVia'],
      carriedFromDate: json['carriedFromDate'],
    );
  }
}

class ProblemModel {
  final String id;
  final int leetcodeId;
  final String titleSlug;
  final String title;
  final String difficulty;
  final List<String> topicTags;
  final double acRate;
  final bool isPaidOnly;

  ProblemModel({
    required this.id,
    required this.leetcodeId,
    required this.titleSlug,
    required this.title,
    required this.difficulty,
    this.topicTags = const [],
    this.acRate = 0,
    this.isPaidOnly = false,
  });

  String get leetcodeUrl => 'https://leetcode.com/problems/$titleSlug/';

  factory ProblemModel.fromJson(Map<String, dynamic> json) {
    return ProblemModel(
      id: json['_id'] ?? json['id'] ?? '',
      leetcodeId: json['leetcodeId'] ?? 0,
      titleSlug: json['titleSlug'] ?? '',
      title: json['title'] ?? '',
      difficulty: json['difficulty'] ?? 'Hard',
      topicTags: List<String>.from(json['topicTags'] ?? []),
      acRate: (json['acRate'] ?? 0).toDouble(),
      isPaidOnly: json['isPaidOnly'] ?? false,
    );
  }
}
