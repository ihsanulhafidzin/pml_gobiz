import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class UserState {
  final bool isLoading;
  final UserModel? user;

  const UserState({this.isLoading = false, this.user});

  UserState copyWith({
    bool? isLoading,
    UserModel? user,
  }) {
    return UserState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
    );
  }
}

class UserNotifier extends StateNotifier<UserState> {
  final AuthService authService;

  UserNotifier(this.authService) : super(const UserState());

  // LOGIN =======================================================
  Future<Map<String, dynamic>> login(String email, String password) async {
    state = state.copyWith(isLoading: true);
    debugPrint("[UserProvider] ⏳ Memulai proses login untuk: $email");

    final result = await authService.login(email, password);
    if (result["success"] != true) {
      state = state.copyWith(isLoading: false);
      debugPrint("[UserProvider] ❌ Login service gagal: ${result['message']}");
      return result;
    }

    final userId = result["userId"];
    debugPrint("[UserProvider] ✅ Login service berhasil. UserId: $userId");
    await _fetchAndSetUser(userId);

    return {"success": true};
  }

  // LOGOUT =======================================================
  Future<void> logout() async {
    await authService.logout();
    state = const UserState(isLoading: false, user: null);
  }

  // CREATE USER CABANG ===========================================
  Future<Map<String, dynamic>> createCabangUser({
    required String email,
    required String password,
    required String branchId,
    required String companyId,
  }) {
    return authService.createCabangUser(
      email: email,
      password: password,
      branchId: branchId,
      companyId: companyId,
    );
  }

  // UPDATE USER NAME ==============================================
  Future<void> updateUserName(String newName) async {
    if (state.user == null) throw Exception("User not logged in");
    state = state.copyWith(isLoading: true);
    try {
      await authService.updateUserName(state.user!.id, newName);
      await _fetchAndSetUser(state.user!.id);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  // UPDATE USER PASSWORD ==========================================
  Future<void> updateUserPassword(
      {required String newPassword, required String oldPassword}) async {
    if (state.user == null) throw Exception("User not logged in");
    state = state.copyWith(isLoading: true);
    try {
      await authService.updateUserPassword(
        userId: state.user!.id,
        newPassword: newPassword,
        oldPassword: oldPassword,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  // UPLOAD PROFILE PHOTO ========================================
  Future<void> uploadProfilePhoto(XFile photo) async {
    if (state.user == null) throw Exception("User not logged in");
    state = state.copyWith(isLoading: true);
    try {
      await authService.uploadProfilePhoto(state.user!.id, photo);
      await _fetchAndSetUser(state.user!.id);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  // PRIVATE HELPER TO FETCH USER =================================
  Future<void> _fetchAndSetUser(String userId) async {
    debugPrint("[UserProvider] ⏳ Mengambil data pengguna dari database...");
    final userDoc = await authService.getUserData(userId);

    if (userDoc == null) {
      debugPrint(
          "[UserProvider] ❌ Data pengguna tidak ditemukan di database. Logout paksa.");
      await authService.logout();
      state = state.copyWith(isLoading: false);
      throw Exception(
          'Login berhasil, tetapi data pengguna tidak ditemukan di database.');
    }

    debugPrint("[UserProvider] ✅ Data pengguna ditemukan. Membuat user model...");
    final model = UserModel.fromJson(userDoc.data, userDoc.$id);
    state = state.copyWith(isLoading: false, user: model);
    debugPrint(
        "[UserProvider] ✅ Proses login/update selesai. Pengguna ${model.name} (${model.role}) berhasil login.");
  }
}

final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  return UserNotifier(AuthService());
});
