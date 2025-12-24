import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/category_model.dart';
import '../../providers/category_provider.dart';

class CategoryManagementPage extends ConsumerWidget {
  const CategoryManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider);
    final categoryNotifier = ref.read(categoryProvider.notifier);

    // Color theme futuristic
    const Color backgroundDeep = Color(0xFF0F1116);
    const Color cardDark = Color(0xFF1A1D24);
    const Color neonBlue = Color(0xFF4DA3FF);
    const Color textWhite = Color(0xFFEDEDED);

    return Scaffold(
      backgroundColor: backgroundDeep,
      appBar: AppBar(
        backgroundColor: backgroundDeep,
        elevation: 0,
        iconTheme: const IconThemeData(color: neonBlue),
        title: const Text(
          'Manajemen Kategori',
          style: TextStyle(
            color: textWhite,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),

      // ==== BODY ====
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: cardDark,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: neonBlue.withAlpha(38),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: neonBlue.withAlpha(38),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.category,
                  color: neonBlue,
                  size: 26,
                ),
              ),
              title: Text(
                category.name,
                style: const TextStyle(
                  color: textWhite,
                  fontWeight: FontWeight.w600,
                  fontSize: 17,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () => _deleteDialog(context, category, categoryNotifier),
              ),
            ),
          );
        },
      ),

      // ==== FAB ====
      floatingActionButton: FloatingActionButton(
        backgroundColor: neonBlue,
        child: const Icon(Icons.add, color: Colors.black),
        onPressed: () =>
            _showAddCategoryDialog(context, categoryNotifier),
      ),
    );
  }

  // ========================================================
  // DELETE DIALOG
  // ========================================================
  void _deleteDialog(BuildContext context, CategoryModel category,
      CategoryNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1D24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Hapus Kategori',
            style: TextStyle(color: Color(0xFFEDEDED)),
          ),
          content: Text(
            'Anda yakin ingin menghapus kategori "${category.name}"?',
            style: const TextStyle(color: Color(0xFFEDEDED)),
          ),
          actions: [
            TextButton(
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Hapus'),
              onPressed: () {
                notifier.removeCategory(category.id!);
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  // ========================================================
  // ADD CATEGORY DIALOG
  // ========================================================
  void _showAddCategoryDialog(
      BuildContext context, CategoryNotifier notifier) {
    final TextEditingController nameController = TextEditingController();

    const Color cardDark = Color(0xFF1A1D24);
    const Color neonBlue = Color(0xFF4DA3FF);
    const Color textWhite = Color(0xFFEDEDED);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: cardDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Tambah Kategori Baru',
            style: TextStyle(color: textWhite, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: nameController,
            cursorColor: neonBlue,
            style: const TextStyle(color: textWhite),
            decoration: InputDecoration(
              labelText: 'Nama Kategori',
              labelStyle:
                  const TextStyle(color: Colors.white70, fontSize: 14),
              prefixIcon: const Icon(Icons.add_box_outlined, color: neonBlue),
              filled: true,
              fillColor: const Color(0xFF0F1116),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: neonBlue, width: 2),
              ),
            ),
          ),
          actions: [
            TextButton(
              child:
                  const Text('Batal', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: neonBlue,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Tambah'),
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  notifier.addCategory(nameController.text);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        );
      },
    );
  }
}
