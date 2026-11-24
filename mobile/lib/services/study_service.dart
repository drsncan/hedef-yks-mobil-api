import '../core/api_client.dart';

class StudyService {
  final ApiClient _apiClient = ApiClient();

  Future<List<dynamic>> getStudies() async {
    try {
      final response = await _apiClient.dio.get('/studies/');
      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      }
      return [];
    } catch (e) {
      print("Calismalar cekilemedi: $e");
      return [];
    }
  }

  Future<bool> addStudy(String subject, int durationMinutes, int questionCount) async {
    try {
      final response = await _apiClient.dio.post(
        '/studies/',
        data: {
          'subject': subject,
          'duration_minutes': durationMinutes,
          'question_count': questionCount,
        },
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Calisma eklenemedi: $e");
      return false;
    }
  }

  Future<bool> updateStudy(int id, String subject, int durationMinutes, int questionCount) async {
    try {
      final response = await _apiClient.dio.put(
        '/studies/$id',
        data: {
          'subject': subject,
          'duration_minutes': durationMinutes,
          'question_count': questionCount,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Calisma guncellenemedi: $e");
      return false;
    }
  }

  Future<bool> deleteStudy(int id) async {
    try {
      final response = await _apiClient.dio.delete('/studies/$id');
      return response.statusCode == 204;
    } catch (e) {
      print("Calisma silinemedi: $e");
      return false;
    }
  }
}