import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductListState {
  final bool isLoading;
  final List<ProductModel> products;
  final String? error;

  ProductListState({
    this.isLoading = false,
    this.products = const [],
    this.error,
  });

  ProductListState copyWith({
    bool? isLoading,
    List<ProductModel>? products,
    String? error,
  }) {
    return ProductListState(
      isLoading: isLoading ?? this.isLoading,
      products: products ?? this.products,
      error: error,
    );
  }
}

class ProductNotifier extends StateNotifier<ProductListState> {
  final ProductService _productService;

  ProductNotifier(this._productService) : super(ProductListState()) {
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final products = await _productService.getProducts();
      state = state.copyWith(isLoading: false, products: products);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addProduct(ProductModel product,
      {required String userId, required String companyId}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _productService.createProduct(product,
          userId: userId, companyId: companyId);
      await fetchProducts(); // Refresh the list after adding
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow; // Re-throw the exception so the UI can catch it
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _productService.updateProduct(product);
      await fetchProducts(); // Refresh the list
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _productService.deleteProduct(productId);
      // Optimistically remove from UI
      state = state.copyWith(
        products: state.products.where((p) => p.id != productId).toList(),
      );
    } catch (e) {
      // If fails, fetch products to get the correct state from the server
      await fetchProducts();
      rethrow;
    }
  }
}

final productServiceProvider = Provider((ref) => ProductService());

final productProvider =
    StateNotifierProvider<ProductNotifier, ProductListState>((ref) {
  return ProductNotifier(ref.watch(productServiceProvider));
});