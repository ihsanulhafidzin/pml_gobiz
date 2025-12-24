import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:image_picker/image_picker.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import '../config/appwrite_client.dart';
import '../config/app_constants.dart';

class AuthService {
  // ========================================================
  // 1. LOGIN USER
  // ========================================================
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      try {
        final sessions = await AppwriteClientConfig.account.listSessions();
        if (sessions.total > 0) {
          await AppwriteClientConfig.account.deleteSessions();
        }
      } catch (e) {
        debugPrint("[AuthService] ⚠️ Gagal hapus session lama: $e");
      }

      final session = await AppwriteClientConfig.account
          .createEmailPasswordSession(email: email, password: password);

      final userDoc = await getUserData(session.userId);
      final role = userDoc?.data['role'];
      final emailVerified = userDoc?.data['emailVerified'] ?? false;

      if (role == AppConstants.roleOwner && !emailVerified) {
        await logout();
        return {
          'success': false,
          'message': 'Email Owner belum diverifikasi via OTP',
        };
      }

      return {'success': true, 'userId': session.userId};
    } on AppwriteException catch (e) {
      return {
        'success': false,
        'message': e.message ?? "Terjadi kesalahan login",
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // ========================================================
  // 2. LOGOUT USER
  // ========================================================
  Future<void> logout() async {
    try {
      final sessions = await AppwriteClientConfig.account.listSessions();
      if (sessions.total > 0) {
        await AppwriteClientConfig.account.deleteSessions();
      }
    } catch (e) {
      debugPrint("[AuthService] ❌ Logout gagal: $e");
    }
  }

  // ========================================================
  // 3. KIRIM OTP 6 DIGIT KE EMAIL USER
  // ========================================================
  Future<Map<String, dynamic>> sendOtpToEmail(String email) async {
    try {
      // Generate OTP 6 digit
      final otp = (Random().nextInt(900000) + 100000).toString();

      // Ambil user berdasarkan email
      final users = await AppwriteClientConfig.database.listDocuments(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        queries: [Query.equal('email', email)],
      );

      if (users.total == 0) {
        return {'success': false, 'message': 'User tidak ditemukan'};
      }

      final userId = users.documents.first.$id;

      // Simpan OTP di database
      await AppwriteClientConfig.database.updateDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        documentId: userId,
        data: {'otp': otp},
      );

      // Kirim email via Gmail
      const gmailEmail =
          "ikhsankhafidin1@gmail.com"; // ganti dengan email pengirim (App Password harus aktif)
      const gmailPassword =
          "hbih ocpc ucnl whnq"; // ganti dengan App Password Gmail

      final smtpServer = gmail(gmailEmail, gmailPassword);

      final message = Message()
        ..from = Address(gmailEmail, 'GoBiz App')
        ..recipients.add(email)
        ..subject = 'Kode OTP GoBiz'
        ..text = 'Kode OTP Anda adalah: $otp\nJangan beri tahu orang lain.';

      try {
        await send(message, smtpServer);
        debugPrint("[AuthService] ✅ OTP dikirim ke $email: $otp");
        return {'success': true, 'message': 'OTP terkirim ke email'};
      } catch (e) {
        debugPrint("[AuthService] ❌ Gagal kirim OTP/email: $e");
        return {'success': false, 'message': 'Gagal kirim OTP/email: $e'};
      }
    } catch (e) {
      debugPrint("[AuthService] ❌ Error sendOtpToEmail: $e");
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // ========================================================
  // 3a. AMBIL USER BERDASARKAN EMAIL
  // ========================================================
  Future<models.Document?> getUserDataByEmail(String email) async {
    try {
      final users = await AppwriteClientConfig.database.listDocuments(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        queries: [Query.equal('email', email)],
      );
      if (users.total == 0) return null;
      return users.documents.first;
    } catch (e) {
      debugPrint("[AuthService] ❌ getUserDataByEmail Error: $e");
      return null;
    }
  }

  // ========================================================
  // 3b. TANDANGI EMAIL VERIFIED
  // ========================================================
  Future<void> markEmailVerified(String userId) async {
    try {
      await AppwriteClientConfig.database.updateDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        documentId: userId,
        data: {'emailVerified': true, 'otp': null},
      );
    } catch (e) {
      debugPrint("[AuthService] ❌ markEmailVerified Error: $e");
    }
  }

  // ========================================================
  // 4. REGISTER OWNER
  // ========================================================
  Future<Map<String, dynamic>> registerOwner({
    required String name,
    required String email,
    required String password,
    required String companyName,
    required String companyAddress,
  }) async {
    try {
      final user = await AppwriteClientConfig.account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: name,
      );

      final companyDoc = await AppwriteClientConfig.database.createDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.companiesCollection,
        documentId: ID.unique(),
        data: {
          'companyName': companyName,
          'companyAddress': companyAddress,
          'ownerId': user.$id,
        },
      );

      await AppwriteClientConfig.database.createDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        documentId: user.$id,
        data: {
          'name': name,
          'email': email,
          'role': AppConstants.roleOwner,
          'companyId': companyDoc.$id,
          'password': password,
          'emailVerified': false,
        },
      );

      // Kirim OTP ke email user
      await sendOtpToEmail(email);

      return {'success': true, 'userId': user.$id};
    } catch (e) {
      debugPrint("[AuthService] ❌ Register Owner gagal: $e");
      return {'success': false, 'message': e.toString()};
    }
  }

  // ========================================================
  // 5. REGISTER CABANG
  // ========================================================
  Future<Map<String, dynamic>> createCabangUser({
    required String email,
    required String password,
    required String companyId,
    required String branchId,
  }) async {
    try {
      final user = await AppwriteClientConfig.account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: "User Cabang",
      );

      await AppwriteClientConfig.database.createDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        documentId: user.$id,
        data: {
          'name': "User Cabang",
          'email': email,
          'role': AppConstants.roleBranch,
          'companyId': companyId,
          'branchId': branchId,
          'password': password,
          'emailVerified': false,
        },
      );

      return {'success': true, 'userId': user.$id};
    } catch (e) {
      debugPrint("[AuthService] ❌ Create Cabang gagal: $e");
      return {'success': false, 'message': e.toString()};
    }
  }

  // ========================================================
  // 6. GET USER DATA
  // ========================================================
  Future<models.Document?> getUserData(String userId) async {
    try {
      return await AppwriteClientConfig.database.getDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        documentId: userId,
      );
    } catch (e) {
      debugPrint("[AuthService] ❌ getUserData Error: $e");
      return null;
    }
  }

  // ========================================================
  // 7. UPDATE USER NAME
  // ========================================================
  Future<void> updateUserName(String userId, String newName) async {
    try {
      await AppwriteClientConfig.account.updateName(name: newName);
      await AppwriteClientConfig.database.updateDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        documentId: userId,
        data: {'name': newName},
      );
    } catch (e) {
      debugPrint("[AuthService] ❌ Gagal update nama: $e");
    }
  }

  // ========================================================
  // 8. UPDATE PASSWORD
  // ========================================================
  Future<void> updateUserPassword({
    required String userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await AppwriteClientConfig.account.updatePassword(
        password: newPassword,
        oldPassword: oldPassword,
      );
      await AppwriteClientConfig.database.updateDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        documentId: userId,
        data: {'password': newPassword},
      );
    } catch (e) {
      debugPrint("[AuthService] ❌ Gagal update password: $e");
    }
  }

  // ========================================================
  // 9. UPLOAD FOTO PROFIL
  // ========================================================
  Future<void> uploadProfilePhoto(String userId, XFile photo) async {
    try {
      final InputFile inputFile = kIsWeb
          ? InputFile.fromBytes(
              bytes: await photo.readAsBytes(),
              filename: photo.name,
            )
          : InputFile.fromPath(path: photo.path, filename: photo.name);

      final file = await AppwriteClientConfig.storage.createFile(
        bucketId: AppConstants.photo,
        fileId: ID.unique(),
        file: inputFile,
      );

      final photoUrl =
          "${AppConstants.endpoint}/storage/buckets/${AppConstants.photo}/files/${file.$id}/view?project=${AppConstants.projectId}";

      await AppwriteClientConfig.database.updateDocument(
        databaseId: AppConstants.databaseId,
        collectionId: AppConstants.usersCollection,
        documentId: userId,
        data: {'photoUrl': photoUrl},
      );
    } catch (e) {
      debugPrint("[AuthService] ❌ Gagal upload foto: $e");
    }
  }
}
