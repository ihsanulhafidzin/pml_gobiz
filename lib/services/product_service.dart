import 'package:appwrite/appwrite.dart';
import '../config/app_constants.dart';
import '../config/appwrite_client.dart';
import '../models/product_model.dart';

class ProductService {
  Future<void> createProduct(ProductModel product,
      {required String userId, required String companyId}) async {
    try {
      await AppwriteClientConfig.database.createDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.productsCollection,
        documentId: ID.unique(),
        data: product.toJson(),
        permissions: [
          'read("users")', // Grant read access to all authenticated users
          'update("user:$userId")', // Allow the creator to update
          'delete("user:$userId")', // Allow the creator to delete
        ],
      );
    } on AppwriteException catch (e) {
      throw Exception('Failed to create product: ${e.message}');
    }
  }

  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await AppwriteClientConfig.database.listDocuments(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.productsCollection,
      );
      return response.documents
          .map((doc) => ProductModel.fromJson(doc.data, doc.$id))
          .toList();
    } on AppwriteException catch (e) {
      throw Exception('Failed to fetch products: ${e.message}');
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    try {
      await AppwriteClientConfig.database.updateDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.productsCollection,
        documentId: product.id!,
        data: product.toJson(),
      );
    } on AppwriteException catch (e) {
      throw Exception('Failed to update product: ${e.message}');
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await AppwriteClientConfig.database.deleteDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.productsCollection,
        documentId: productId,
      );
    } on AppwriteException catch (e) {
      throw Exception('Failed to delete product: ${e.message}');
    }
  }
}