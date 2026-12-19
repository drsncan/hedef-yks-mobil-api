import '../core/api_client.dart';

class ExamService {
  final ApiClient _apiClient = ApiClient();

  Future<List<dynamic>> getExams({String? examType}) async {
    try {
      final response = await _apiClient.dio.get(
        '/exams/',
        queryParameters: examType != null ? {'exam_type': examType} : null,
      );
      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      }
      return [];
    } catch (e) {
      print("Denemeler cekilemedi: $e");
      return [];
    }
  }

  Future<bool> addExam({
    required String examName,
    required String examType,
    required List<dynamic> subjects,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/exams/',
        data: {
          'exam_name': examName,
          'exam_type': examType,
          'subjects': subjects,
        },
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Deneme eklenemedi: $e");
      return false;
    }
  }

  Future<bool> updateExam({
    required int id,
    required String examName,
    required String examType,
    required List<dynamic> subjects,
  }) async {
    try {
      final response = await _apiClient.dio.put(
        '/exams/$id',
        data: {
          'exam_name': examName,
          'exam_type': examType,
          'subjects': subjects,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Deneme guncellenemedi: $e");
      return false;
    }
  }

  Future<bool> deleteExam(int id) async {
    try {
      final response = await _apiClient.dio.delete('/exams/$id');
      return response.statusCode == 204;
    } catch (e) {
      print("Deneme silinemedi: $e");
      return false;
    }
  }
}