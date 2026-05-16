import 'dart:convert';
import 'package:hive/hive.dart';
import '../../features/home/data/models/assignment_model.dart';

class CacheManager {
  static const String _todayBoxName = 'today_assignments';
  static const String _todayKey = 'today_data';
  static const String _todayDateKey = 'today_date';

  Future<void> cacheTodayAssignments(List<AssignmentModel> assignments) async {
    final box = await Hive.openBox(_todayBoxName);
    final jsonList = assignments.map((a) => _assignmentToJson(a)).toList();
    await box.put(_todayKey, jsonEncode(jsonList));
    await box.put(_todayDateKey, DateTime.now().toIso8601String().substring(0, 10));
  }

  Future<List<AssignmentModel>?> getCachedTodayAssignments() async {
    final box = await Hive.openBox(_todayBoxName);
    final cachedDate = box.get(_todayDateKey) as String?;
    final today = DateTime.now().toIso8601String().substring(0, 10);

    if (cachedDate != today) return null;

    final jsonString = box.get(_todayKey) as String?;
    if (jsonString == null) return null;

    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((j) => AssignmentModel.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<void> clearCache() async {
    final box = await Hive.openBox(_todayBoxName);
    await box.clear();
  }

  Map<String, dynamic> _assignmentToJson(AssignmentModel a) {
    return {
      '_id': a.id,
      'userId': a.userId,
      'problemId': {
        '_id': a.problem.id,
        'leetcodeId': a.problem.leetcodeId,
        'titleSlug': a.problem.titleSlug,
        'title': a.problem.title,
        'difficulty': a.problem.difficulty,
        'topicTags': a.problem.topicTags,
        'acRate': a.problem.acRate,
        'isPaidOnly': a.problem.isPaidOnly,
      },
      'assignedDate': a.assignedDate,
      'status': a.status,
      'solvedAt': a.solvedAt?.toIso8601String(),
      'solvedVia': a.solvedVia,
      'carriedFromDate': a.carriedFromDate,
    };
  }
}
