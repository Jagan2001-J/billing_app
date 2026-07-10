import '../../core/network/api_client.dart';
import '../../core/constants/constants.dart';
import '../models/shop_profile.dart';

class ShopRepository {
  final ApiClient apiClient;

  ShopRepository(this.apiClient);

  Future<ShopProfile> getProfile() async {
    final response = await apiClient.get(AppConstants.pathShopProfile);
    return ShopProfile.fromJson(response.data);
  }

  Future<ShopProfile> updateProfile(ShopProfile profile) async {
    final response = await apiClient.put(
      AppConstants.pathShopProfile,
      data: profile.toJson(),
    );
    return ShopProfile.fromJson(response.data);
  }
}
