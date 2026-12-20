import '../core/api_client.dart';

class CurriculumService {
  final ApiClient _apiClient = ApiClient();

  Future<List<dynamic>> getTopics({String? examType, String? subjectName}) async {
    try {
      final params = <String, dynamic>{};
      if (examType != null) params['exam_type'] = examType;
      if (subjectName != null) params['subject_name'] = subjectName;

      final response = await _apiClient.dio.get(
        '/curriculum/',
        queryParameters: params.isNotEmpty ? params : null,
      );
      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      }
      return [];
    } catch (e) {
      print('Mufredat cekilemedi: $e');
      return [];
    }
  }

  Future<bool> addTopic({
    required String examType,
    required String subjectName,
    required String topicName,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/curriculum/',
        data: {
          'exam_type': examType,
          'subject_name': subjectName,
          'topic_name': topicName,
        },
      );
      return response.statusCode == 201;
    } catch (e) {
      print('Konu eklenemedi: $e');
      return false;
    }
  }

  Future<bool> updateTopic({
    required int id,
    required String examType,
    required String subjectName,
    required String topicName,
  }) async {
    try {
      final response = await _apiClient.dio.put(
        '/curriculum/$id',
        data: {
          'exam_type': examType,
          'subject_name': subjectName,
          'topic_name': topicName,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Konu guncellenemedi: $e');
      return false;
    }
  }

  Future<bool> deleteTopic(int id) async {
    try {
      final response = await _apiClient.dio.delete('/curriculum/$id');
      return response.statusCode == 204;
    } catch (e) {
      print('Konu silinemedi: $e');
      return false;
    }
  }
}