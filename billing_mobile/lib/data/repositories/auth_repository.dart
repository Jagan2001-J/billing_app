import '../../core/network/api_client.dart';
import '../../core/constants/constants.dart';

class AuthRepository {
  final ApiClient apiClient;

  AuthRepository(this.apiClient);

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await apiClient.post(
      AppConstants.pathLogin,
      data: {'username': username, 'password': password},
    );
    return response.data;
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    await apiClient.post(
      AppConstants.pathChangePassword,
      data: {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
    );
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await apiClient.get(AppConstants.pathMe);
    return response.data;
  }
}
