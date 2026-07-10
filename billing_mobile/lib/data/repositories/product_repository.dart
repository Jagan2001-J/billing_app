import '../../core/network/api_client.dart';
import '../../core/constants/constants.dart';
import '../models/product.dart';

class ProductRepository {
  final ApiClient apiClient;

  ProductRepository(this.apiClient);

  Future<List<Product>> getProducts() async {
    final response = await apiClient.get(AppConstants.pathProducts);
    final List data = response.data;
    return data.map((item) => Product.fromJson(item)).toList();
  }

  Future<List<Product>> searchProducts(String query) async {
    final response = await apiClient.get(
      AppConstants.pathProductsSearch,
      queryParameters: {'query': query},
    );
    final List data = response.data;
    return data.map((item) => Product.fromJson(item)).toList();
  }

  Future<Product> getProductById(int id) async {
    final response = await apiClient.get('${AppConstants.pathProducts}/$id');
    return Product.fromJson(response.data);
  }

  Future<Product> createProduct(Product product) async {
    final response = await apiClient.post(
      AppConstants.pathProducts,
      data: product.toJson(),
    );
    return Product.fromJson(response.data);
  }

  Future<Product> updateProduct(int id, Product product) async {
    final response = await apiClient.put(
      '${AppConstants.pathProducts}/$id',
      data: product.toJson(),
    );
    return Product.fromJson(response.data);
  }

  Future<void> deleteProduct(int id) async {
    await apiClient.delete('${AppConstants.pathProducts}/$id');
  }
}
