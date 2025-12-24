import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as aw;

import '../config/appwrite_client.dart';

class CompanyService {
  CompanyService._();
  static final CompanyService instance = CompanyService._();

  final Databases _db = AppwriteClientConfig.database;

  static const String databaseId = "6926d144001b19890cfe";
  static const String companyCollectionId = "693838010018fcfe7377";

  /// Ambil 1 perusahaan berdasarkan ID
  Future<String> getCompanyName(String companyId) async {
    try {
      final document = await _db.getDocument(
        databaseId: databaseId,
        collectionId: companyCollectionId,
        documentId: companyId,
      );

      // gunakan field yang benar: companyName
      return document.data["companyName"]?.toString() ?? "-";
    } catch (e) {
      return "-";
    }
  }
}
