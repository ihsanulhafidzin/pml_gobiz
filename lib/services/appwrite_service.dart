import 'dart:convert';
import 'package:appwrite/appwrite.dart';

import '../config/appwrite_client.dart';
import '../config/app_constants.dart';

class AppwriteService {
  // ================= ACCOUNT =================
  final Account _account = Account(AppwriteClientConfig.client);

  Future<String?> getCurrentUserId() async {
    try {
      final user = await _account.get();
      return user.$id;
    } catch (_) {
      return null;
    }
  }

  Future<String?> getCurrentCashierId() async {
    try {
      final user = await _account.get();

      final doc = await AppwriteClientConfig.database.getDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        documentId: user.$id,
      );

      if (doc.data['role'] != 'cabang') {
        return null;
      }

      return doc.$id; // ✅ INI ID USER CABANG
    } catch (_) {
      return null;
    }
  }

  // ================= TAMBAHAN INI (WAJIB) =================
  /// Mengambil DOCUMENT ID user dari collection users
  /// Berdasarkan auth_user_id (Account.$id)
  Future<String?> getCurrentUserDocumentId() async {
    try {
      final user = await _account.get();

      final res = await AppwriteClientConfig.database.listDocuments(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        queries: [Query.equal("auth_user_id", user.$id)],
      );

      if (res.documents.isEmpty) return null;
      return res.documents.first.$id;
    } catch (e) {
      return null;
    }
  }

  // ================= FUNCTIONS =================
  Future<Map<String, dynamic>> createExecution({
    required String functionId,
    required Map<String, dynamic> body,
  }) async {
    final execution = await AppwriteClientConfig.functions.createExecution(
      functionId: functionId,
      body: jsonEncode(body),
    );

    if (execution.responseBody == null || execution.responseBody!.isEmpty) {
      throw Exception('Response kosong dari Appwrite Function');
    }

    return jsonDecode(execution.responseBody!);
  }

  Future<String?> getCurrentUserBranchId() async {
  try {
    // Ambil user login
    final user = await _account.get();

    // Ambil document user dari collection users
    final doc = await _db.getDocument(
      databaseId: AppConstants.databaseId,
      collectionId: AppConstants.usersCollection,
      documentId: user.$id,
    );

    final branch = doc.data['branchId'];

    // Relationship → ambil $id
    return branch is Map ? branch['\$id'] : null;
  } catch (e) {
    return null;
  }
}


  // ================= DATABASE =================
  final Databases _db = AppwriteClientConfig.database;

  // ================= TRANSACTIONS =================
  Future<String> createTransaction({
    required String branchId,
    required String cashierId,
    required String ownerId,
    required String invoiceNumber,
    required int subtotal,
    required int total,
    required String paymentMethod,
    required String paymentStatus,
    required String paymentId,
    String? paymentQr,
  }) async {
    final doc = await _db.createDocument(
      databaseId: AppConstants.databaseId,
      collectionId: AppConstants.transactionsCollectionId,
      documentId: ID.unique(),
      data: {
        "branch_id": branchId,
        "cashier_id": cashierId,
        "owner_id": ownerId,
        "invoice_number": invoiceNumber,
        "subtotal": subtotal,
        "total": total,
        "payment_method": paymentMethod,
        "payment_status": paymentStatus,
        "payment_id": paymentId,
        "payment_qr": paymentQr ?? "-",
      },
    );

    return doc.$id;
  }

  // ================= TRANSACTION ITEMS =================
  Future<void> createTransactionItem({
    required String transactionId,
    required String productId,
    required String name,
    required int qty,
    required int price,
    required int subtotal,
  }) async {
    await _db.createDocument(
      databaseId: AppConstants.databaseId,
      collectionId: AppConstants.transactionItemsCollectionId,
      documentId: ID.unique(),
      data: {
        "transaction_id": transactionId,
        "product_id": productId,
        "name": name,
        "qty": qty,
        "price": price,
        "subtotal": subtotal,
      },
    );
  }
}
