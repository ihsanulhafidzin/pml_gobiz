import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'add_product_page.dart';
import 'view_products_page.dart';
import 'category_management_page.dart';

class InventoryManagementPage extends ConsumerWidget {
  const InventoryManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1116), // Background Deep Navy
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1116),
        elevation: 0,
        title: const Text(
          'Manajemen Inventori',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMenuCard(
              context: context,
              icon: Icons.add_box,
              title: 'Tambah Produk',
              subtitle: 'Tambahkan produk baru ke dalam inventori.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddProductPage()),
                );
              },
            ),
            const SizedBox(height: 18),
            _buildMenuCard(
              context: context,
              icon: Icons.list_alt,
              title: 'Lihat Produk',
              subtitle: 'Lihat dan kelola semua produk yang ada.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ViewProductsPage()),
                );
              },
            ),
            const SizedBox(height: 18),
            _buildMenuCard(
              context: context,
              icon: Icons.category,
              title: 'Manajemen Kategori',
              subtitle: 'Kelola kategori untuk produk Anda.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CategoryManagementPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24), // Card Dark
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4DA3FF).withAlpha(63), // Neon Soft Blue Glow
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(22.0),
          child: Row(
            children: [
              Icon(
                icon,
                size: 40,
                color: const Color(0xFF4DA3FF), // Neon Soft Blue
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Colors.white, // Text putih premium
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withAlpha(178),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Color(0xFF4DA3FF), // Neon Soft Blue
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
