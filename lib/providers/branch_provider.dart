import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/branch_service.dart';
import '../models/branch_model.dart';

class BranchState {
  final bool isLoading;
  final List<BranchModel> branches;

  const BranchState({
    this.isLoading = false,
    this.branches = const [],
  });

  BranchState copyWith({
    bool? isLoading,
    List<BranchModel>? branches,
  }) {
    return BranchState(
      isLoading: isLoading ?? this.isLoading,
      branches: branches ?? this.branches,
    );
  }
}

class BranchNotifier extends StateNotifier<BranchState> {
  final BranchService service;

  BranchNotifier(this.service) : super(const BranchState());

  Future<void> loadBranches(String companyId) async {
    state = state.copyWith(isLoading: true);

    final docs = await service.getBranchesByCompany(companyId);
    final list =
        docs.map((d) => BranchModel.fromJson(d.data, d.$id)).toList();

    state = state.copyWith(isLoading: false, branches: list);
  }

  Future<Map<String, dynamic>> createBranch({
    required String companyId,
    required String name,
    required String address,
    required String createdBy,
  }) async {
    final result = await service.createBranch(
      companyId: companyId,
      name: name,
      address: address,
      createdBy: createdBy,
    );

    if (result["success"] == true) {
      await loadBranches(companyId);
    }

    return result;
  }

  Future<void> deleteBranch(String companyId, String branchId) async {
    await service.deleteBranch(branchId);
    await loadBranches(companyId);
  }

  Future<void> updateBranch({
    required String companyId,
    required String branchId,
    required String name,
    required String address,
  }) async {
    await service.updateBranch(
      branchId: branchId,
      name: name,
      address: address,
    );
    await loadBranches(companyId);
  }
}

final branchProvider =
    StateNotifierProvider<BranchNotifier, BranchState>((ref) {
  return BranchNotifier(BranchService());
});
