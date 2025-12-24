import 'package:appwrite/appwrite.dart';
import '../config/app_constants.dart';
import '../config/appwrite_client.dart';
import '../models/laporan_model.dart';
import '../models/product_model.dart';

class LaporanService {
  Future<void> createLaporan(LaporanModel laporan) async {
    try {
      await AppwriteClientConfig.database.createDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.laporanCollection,
        documentId: ID.unique(),
        data: laporan.toJson(),
      );
    } on AppwriteException catch (e) {
      throw Exception('Failed to create laporan: ${e.message}');
    }
  }

  Future<List<LaporanModel>> getLaporanByBranch(String branchesId) async {
    try {
      final response = await AppwriteClientConfig.database.listDocuments(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.laporanCollection,
        queries: [
          Query.equal('branchesId', branchesId),
        ],
      );

      List<LaporanModel> laporans = [];
      for (var doc in response.documents) {
        final productDoc = await AppwriteClientConfig.database.getDocument(
          databaseId: AppConstants.databaseId,
          collectionId: AppConstants.productsCollection,
          documentId: doc.data['productId'],
        );
        final product = ProductModel.fromJson(productDoc.data, productDoc.$id);
        final laporan = LaporanModel.fromJson(doc.data, doc.$id);
        laporan.product = product;
        laporans.add(laporan);
      }
      return laporans;
    } on AppwriteException catch (e) {
      throw Exception('Failed to fetch laporans: ${e.message}');
    }
  }
}
