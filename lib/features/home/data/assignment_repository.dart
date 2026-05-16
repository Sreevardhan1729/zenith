import '../../../core/network/api_client.dart';
import '../../../core/constants/api_endpoints.dart';
import 'models/assignment_model.dart';

class AssignmentRepository {
  final ApiClient _apiClient;

  AssignmentRepository(this._apiClient);

  Future<List<AssignmentModel>> assignDaily() async {
    final response = await _apiClient.post(ApiEndpoints.assign);
    final assignments = response['data']['assignments'] as List;
    return assignments.map((a) => AssignmentModel.fromJson(a)).toList();
  }

  Future<List<AssignmentModel>> getToday() async {
    final response = await _apiClient.get(ApiEndpoints.today);
    final assignments = response['data']['assignments'] as List;
    return assignments.map((a) => AssignmentModel.fromJson(a)).toList();
  }

  Future<AssignmentModel> markSolved(String assignmentId) async {
    final response = await _apiClient.post(ApiEndpoints.solve(assignmentId));
    return AssignmentModel.fromJson(response['data']['assignment']);
  }

  Future<AssignmentModel> markSkipped(String assignmentId) async {
    final response = await _apiClient.post(ApiEndpoints.skip(assignmentId));
    return AssignmentModel.fromJson(response['data']['assignment']);
  }

  Future<AssignmentModel> carryOver(String assignmentId) async {
    final response = await _apiClient.post(ApiEndpoints.carryOver(assignmentId));
    return AssignmentModel.fromJson(response['data']['assignment']);
  }

  Future<List<AssignmentModel>> getHistory({int page = 1, int limit = 30}) async {
    final response = await _apiClient.get(
      ApiEndpoints.history,
      queryParameters: {'page': page, 'limit': limit},
    );
    final assignments = response['data']['assignments'] as List;
    return assignments.map((a) => AssignmentModel.fromJson(a)).toList();
  }
}
