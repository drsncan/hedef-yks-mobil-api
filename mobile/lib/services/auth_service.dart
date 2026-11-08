import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();

  Future<String?> login(String email, String password) async {
    try {
      // Backend (Swagger) form-data beklediği için veriyi FormData ile gönderiyoruz
      var formData = FormData.fromMap({
        'username': email,
        'password': password,
      });

      final response = await _apiClient.dio.post(
        '/auth/login',
        data: formData,
      );

      if (response.statusCode == 200) {
        final token = response.data['access_token'];
        final role = response.data['role']; // 'admin' veya 'student'

        // Token ve rolü telefonda güvenli bir şekilde saklıyoruz
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', token);
        await prefs.setString('user_role', role);

        return role; // Başarılıysa yönlendirme yapmak için rolü döndürüyoruz
      }
    } catch (e) {
      print("Giris basarisiz: $e");
      return null; // Hata durumunda null döner
    }
    return null;
  }
}