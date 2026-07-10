import 'package:flutter/material.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductRepository productRepository;

  bool _isLoading = false;
  String? _errorMessage;
  List<Product> _products = [];
  List<Product> _searchResults = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Product> get products => _products;
  List<Product> get searchResults => _searchResults.isEmpty && _products.isNotEmpty ? _products : _searchResults;

  ProductViewModel(this.productRepository) {
    fetchProducts();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> fetchProducts() async {
    _setLoading(true);
    _setError(null);
    try {
      _products = await productRepository.getProducts();
      _searchResults = [];
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError('Failed to fetch products.');
    }
  }

  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _setLoading(true);
    try {
      _searchResults = await productRepository.searchProducts(query);
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      // Fallback local filtering in case network fails
      _searchResults = _products
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
      notifyListeners();
    }
  }

  Future<bool> addProduct(Product product) async {
    _setLoading(true);
    _setError(null);
    try {
      await productRepository.createProduct(product);
      await fetchProducts();
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to add product.');
      return false;
    }
  }

  Future<bool> editProduct(int id, Product product) async {
    _setLoading(true);
    _setError(null);
    try {
      await productRepository.updateProduct(id, product);
      await fetchProducts();
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to update product.');
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    _setLoading(true);
    _setError(null);
    try {
      await productRepository.deleteProduct(id);
      await fetchProducts();
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to delete product.');
      return false;
    }
  }
}
