import 'package:appwrite/appwrite.dart';
import '../config/app_constants.dart';
import '../config/appwrite_client.dart';

class BranchService {
  // CREATE CABANG =======================================
  Future<Map<String, dynamic>> createBranch({
    required String companyId,
    required String name,
    required String address,
    required String createdBy,
  }) async {
    try {
      final doc = await AppwriteClientConfig.database.createDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.branchesCollection,
        documentId: ID.unique(),
        data: {
          'companyId': companyId,
          'name': name,
          'address': address,
          'createdBy': createdBy,
        },
      );

      return {
        "success": true,
        "branchId": doc.$id,
      };
    } catch (e) {
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  // GET LIST CABANG =====================================
  Future<List<dynamic>> getBranchesByCompany(String companyId) async {
    try {
      final docs = await AppwriteClientConfig.database.listDocuments(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.branchesCollection,
        queries: [
          Query.equal("companyId", companyId),
        ],
      );
      return docs.documents;
    } catch (e) {
      return [];
    }
  }

  // UPDATE CABANG =======================================
  Future<Map<String, dynamic>> updateBranch({
    required String branchId,
    required String name,
    required String address,
  }) async {
    try {
      await AppwriteClientConfig.database.updateDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.branchesCollection,
        documentId: branchId,
        data: {
          'name': name,
          'address': address,
        },
      );
      return {"success": true};
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  // DELETE CABANG =======================================
  Future<void> deleteBranch(String branchId) async {
    await AppwriteClientConfig.database.deleteDocument(
      databaseId: AppConstants.databaseId,
      collectionId: AppConstants.branchesCollection,
      documentId: branchId,
    );
  }
}
