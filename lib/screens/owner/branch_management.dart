import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/user_provider.dart';
import '../../providers/branch_provider.dart';
import '../../utils/helpers.dart';
import '../../models/branch_model.dart'; // Assuming branch_model.dart exists

class BranchManagement extends ConsumerStatefulWidget {
  const BranchManagement({super.key});

  @override
  ConsumerState<BranchManagement> createState() => _BranchManagementState();
}

class _BranchManagementState extends ConsumerState<BranchManagement> {
  final name = TextEditingController();
  final address = TextEditingController();

  // field untuk user cabang
  final cabangEmail = TextEditingController();
  final cabangPassword = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userState = ref.read(userProvider);
      final user = userState.user;

      if (user == null || user.companyId == null) {
        Helpers.showError(
          context,
          "Data perusahaan tidak ditemukan, silakan login ulang.",
        );
        Navigator.of(context).pop();
        return;
      }

      ref.read(branchProvider.notifier).loadBranches(user.companyId!);
    });
  }

  void _showBranchDetailDialog(BranchModel branch) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(branch.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Alamat: ${branch.address}'),
              // TODO: Add more details if available, like associated user
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _showEditBranchDialog(BranchModel branch) {
    final editNameController = TextEditingController(text: branch.name);
    final editAddressController = TextEditingController(text: branch.address);
    final formKey = GlobalKey<FormState>();
    final user = ref.read(userProvider).user;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Cabang'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: editNameController,
                  decoration: const InputDecoration(labelText: 'Nama Cabang'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama cabang tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: editAddressController,
                  decoration: const InputDecoration(labelText: 'Alamat Cabang'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Alamat cabang tidak boleh kosong';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  await ref
                      .read(branchProvider.notifier)
                      .updateBranch(
                        companyId: user!.companyId!,
                        branchId: branch.id,
                        name: editNameController.text.trim(),
                        address: editAddressController.text.trim(),
                      );
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    name.dispose();
    address.dispose();
    cabangEmail.dispose();
    cabangPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final branchState = ref.watch(branchProvider);
    final user = ref.watch(userProvider).user;

    if (user == null || user.companyId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Manajemen Cabang")),
        body: const Center(
          child: Text(
            "User / perusahaan belum siap. Coba kembali dan login ulang.",
          ),
        ),
      );
    }

    // asumsikan UserModel punya field id (uid Appwrite)
    final createdBy = user.id;

    return Scaffold(
      appBar: AppBar(title: const Text("Manajemen Cabang")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // FORM CABANG
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: "Nama Cabang"),
            ),
            TextField(
              controller: address,
              decoration: const InputDecoration(labelText: "Alamat Cabang"),
            ),
            const SizedBox(height: 16),

            // FORM USER CABANG
            TextField(
              controller: cabangEmail,
              decoration: const InputDecoration(labelText: "Email User Cabang"),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: cabangPassword,
              decoration: const InputDecoration(
                labelText: "Password User Cabang",
              ),
              obscureText: true,
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: branchState.isLoading
                  ? null
                  : () async {
                      // Validasi input
                      if (name.text.trim().isEmpty ||
                          address.text.trim().isEmpty ||
                          cabangEmail.text.trim().isEmpty ||
                          cabangPassword.text.trim().isEmpty) {
                        Helpers.showError(
                          context,
                          "Nama, alamat cabang, email, dan password wajib diisi.",
                        );
                        return;
                      }

                      // 1. Buat cabang dulu
                      final res = await ref
                          .read(branchProvider.notifier)
                          .createBranch(
                            companyId: user.companyId!,
                            name: name.text.trim(),
                            address: address.text.trim(),
                            createdBy: createdBy,
                          );

                      if (!context.mounted) return;

                      if (res["success"] == true) {
                        final branchId = res["branchId"];
                        if (branchId == null) {
                          Helpers.showError(
                            context,
                            "Cabang berhasil dibuat, tapi ID cabang tidak ditemukan.",
                          );
                          return;
                        }

                        // 2. Buat user cabang setelah cabang berhasil
                        final userRes = await ref
                            .read(userProvider.notifier)
                            .createCabangUser(
                              email: cabangEmail.text.trim(),
                              password: cabangPassword.text.trim(),
                              branchId: branchId,
                              companyId: user.companyId!,
                            );

                        if (!context.mounted) return;

                        if (userRes["success"] == true) {
                          Helpers.showSuccess(
                            context,
                            "Cabang dan user cabang berhasil dibuat.",
                          );
                          // bersihkan form
                          name.clear();
                          address.clear();
                          cabangEmail.clear();
                          cabangPassword.clear();
                          // refresh daftar cabang
                          ref
                              .read(branchProvider.notifier)
                              .loadBranches(user.companyId!);
                        } else {
                          if (!context.mounted) return;
                          Helpers.showError(
                            context,
                            userRes["message"] ??
                                "Cabang tersimpan, tapi gagal membuat user cabang.",
                          );
                        }
                      } else {
                        if (!context.mounted) return;
                        Helpers.showError(
                          context,
                          res["message"] ?? "Gagal menambah cabang.",
                        );
                      }
                    },
              child: const Text("Tambah Cabang + User"),
            ),

            const SizedBox(height: 20),

            // LIST CABANG
            Expanded(
              child: branchState.isLoading && branchState.branches.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : branchState.branches.isEmpty
                  ? const Center(child: Text("Belum ada cabang."))
                  : RefreshIndicator(
                      onRefresh: () => ref
                          .read(branchProvider.notifier)
                          .loadBranches(user.companyId!),
                      child: ListView.builder(
                        itemCount: branchState.branches.length,
                        itemBuilder: (context, i) {
                          final b = branchState.branches[i];
                          return Card(
                            child: ListTile(
                              title: Text(b.name),
                              subtitle: Text(b.address),
                              onTap: () => _showBranchDetailDialog(b),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () => _showEditBranchDialog(b),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      // Optional: Show a confirmation dialog before deleting
                                      ref
                                          .read(branchProvider.notifier)
                                          .deleteBranch(user.companyId!, b.id);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
