import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import '../config/appwrite_client.dart';

class UserService {
  // Singleton
  UserService._private();
  static final UserService instance = UserService._private();

  final Databases _db = AppwriteClientConfig.database;

  final String databaseId = "6926d144001b19890cfe";
  final String userCollectionId = "69386201002764232c42";

  /// Ambil semua user (Fix Relasi Many-to-One)
  Future<List<Map<String, dynamic>>> getUsers() async {
    try {
      // pastikan session masih aktif
      await AppwriteClientConfig.account.get();

      final res = await _db.listDocuments(
        databaseId: databaseId,
        collectionId: userCollectionId,
        queries: [Query.orderAsc("name")],
      );

      // Konversi data + fix relasi companyId
      return res.documents.map((Document d) {
        final rawData = Map<String, dynamic>.from(d.data);

        // ================================
        // FIX: companyId adalah Document
        // ================================
        if (rawData["companyId"] != null && rawData["companyId"] is Document) {
          final companyDoc = rawData["companyId"] as Document;

          rawData["companyId"] = {
            "\$id": companyDoc.$id,
            ...Map<String, dynamic>.from(companyDoc.data),
          };
        }

        return {"\$id": d.$id, ...rawData};
      }).toList();
    } on AppwriteException catch (e) {
      throw Exception("Gagal mengambil user: ${e.message}");
    } catch (e) {
      throw Exception("Error: $e");
    }
  }
}
