import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import 'edit_product_page.dart';

class ProductDetailPage extends ConsumerWidget {
  final ProductModel product;

  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the provider to get the latest product list
    final productListState = ref.watch(productProvider);
    // Find the latest version of the product from the state
    final latestProduct = productListState.products.firstWhere(
      (p) => p.id == product.id,
      orElse: () => product, // Fallback to the initial product
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(latestProduct.productName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProductPage(product: latestProduct),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final bool confirm = await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Konfirmasi'),
                      content: const Text(
                          'Apakah Anda yakin ingin menghapus produk ini?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  ) ??
                  false;

              if (confirm) {
                try {
                  await ref
                      .read(productProvider.notifier)
                      .deleteProduct(latestProduct.id!);
                  if (context.mounted) {
                    Navigator.of(context).pop(); // Go back to the list page
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Gagal menghapus: $e')),
                    );
                  }
                }
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (latestProduct.imageUrl != null &&
                latestProduct.imageUrl!.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.0),
                  child: Builder(builder: (context) {
                    debugPrint('Loading image in detail: ${latestProduct.imageUrl}');
                    return Image.network(
                      latestProduct.imageUrl!,
                      height: 250,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint('Detail image failed to load: ${latestProduct.imageUrl} - Error: $error');
                        return const Icon(Icons.image_not_supported,
                            size: 150, color: Colors.redAccent);
                      },
                    );
                  }),
                ),
              )
            else
              const Center(
                child: Icon(
                  Icons.image,
                  size: 150,
                  color: Colors.grey,
                ),
              ),
            const SizedBox(height: 20),
            _buildDetailRow('Nama Produk', latestProduct.productName),
            _buildDetailRow(
                'Deskripsi', latestProduct.productDescription ?? '-'),
            _buildDetailRow(
                'Harga', 'Rp ${latestProduct.price.toStringAsFixed(0)}'),
            _buildDetailRow('Stok', latestProduct.stockQuantity.toString()),
            _buildDetailRow('Kategori', latestProduct.category),
            _buildDetailRow(
                'Dibuat pada', latestProduct.createdAt?.toString() ?? '-'),
            _buildDetailRow(
                'Diperbarui pada', latestProduct.updatedAt?.toString() ?? '-'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}