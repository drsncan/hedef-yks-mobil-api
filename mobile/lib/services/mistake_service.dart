import 'package:dio/dio.dart';
import '../core/api_client.dart';

class MistakeService {
  final ApiClient _apiClient = ApiClient();

  String get baseUrl => _apiClient.dio.options.baseUrl;

  Future<List<dynamic>> getMistakes({String? rootCause, String? subject}) async {
    try {
      final params = <String, dynamic>{};
      if (rootCause != null) params['root_cause'] = rootCause;
      if (subject != null) params['subject'] = subject;

      final response = await _apiClient.dio.get(
        '/mistakes/',
        queryParameters: params.isNotEmpty ? params : null,
      );
      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      }
      return [];
    } catch (e) {
      print('Hata defteri cekilemedi: $e');
      return [];
    }
  }

  Future<bool> addMistake({
    required String subject,
    required String topic,
    required String rootCause,
    String? note,
    String? imagePath,
  }) async {
    try {
      final formMap = <String, dynamic>{
        'subject': subject,
        'topic': topic,
        'root_cause': rootCause,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      };

      if (imagePath != null && imagePath.isNotEmpty) {
        formMap['image'] = await MultipartFile.fromFile(
          imagePath,
          filename: imagePath.split(RegExp(r'[/\\]')).last,
        );
      }

      final formData = FormData.fromMap(formMap);
      final response = await _apiClient.dio.post('/mistakes/', data: formData);
      return response.statusCode == 201;
    } catch (e) {
      print('Hata kaydi eklenemedi: $e');
      return false;
    }
  }

  Future<bool> deleteMistake(int id) async {
    try {
      final response = await _apiClient.dio.delete('/mistakes/$id');
      return response.statusCode == 204;
    } catch (e) {
      print('Hata kaydi silinemedi: $e');
      return false;
    }
  }
}