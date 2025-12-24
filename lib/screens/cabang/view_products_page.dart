import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/product_provider.dart';
import 'product_detail_page.dart';
import '../../config/app_constants.dart';

class ViewProductsPage extends ConsumerWidget {
  const ViewProductsPage({super.key});

  String? getProductImageUrl(String? imageUrlOrId) {
    if (imageUrlOrId == null || imageUrlOrId.isEmpty) return null;
    // Jika URL sudah lengkap, return langsung
    if (imageUrlOrId.startsWith('http')) return imageUrlOrId;

    // Jika yang disimpan adalah fileId dari Appwrite Storage
    return "${AppConstants.endpoint}/storage/buckets/${AppConstants.photo}/files/$imageUrlOrId/view?project=${AppConstants.projectId}";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productState = ref.watch(productProvider);

    const Color bgDark = Color(0xFF0F1116);
    const Color cardDark = Color(0xFF1A1D24);
    const Color neonBlue = Color(0xFF4DA3FF);

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: cardDark,
        elevation: 10,
        shadowColor: neonBlue.withAlpha(153),
        title: const Text(
          'Daftar Produk',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: productState.isLoading
          ? const Center(child: CircularProgressIndicator(color: neonBlue))
          : productState.error != null
          ? Center(
              child: Text(
                'Error: ${productState.error}',
                style: const TextStyle(color: Colors.redAccent),
              ),
            )
          : productState.products.isEmpty
          ? const Center(
              child: Text(
                'Belum ada produk.',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: productState.products.length,
              itemBuilder: (context, index) {
                final product = productState.products[index];
                final imageUrl = getProductImageUrl(product.imageUrl);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: cardDark,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: neonBlue.withAlpha(63),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProductDetailPage(product: product),
                        ),
                      );
                    },
                    contentPadding: const EdgeInsets.all(16),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 60,
                        height: 60,
                        child: imageUrl != null
                            ? Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  debugPrint(
                                    'Image failed to load: $imageUrl - $error',
                                  );
                                  return Container(
                                    color: Colors.white10,
                                    child: const Icon(
                                      Icons.broken_image,
                                      color: Colors.redAccent,
                                      size: 28,
                                    ),
                                  );
                                },
                              )
                            : Container(
                                color: Colors.white10,
                                child: const Icon(
                                  Icons.image,
                                  color: neonBlue,
                                  size: 28,
                                ),
                              ),
                      ),
                    ),
                    title: Text(
                      product.productName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kategori: ${product.category}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            'Stok: ${product.stockQuantity}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: Text(
                      'Rp ${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: neonBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        shadows: [Shadow(color: neonBlue, blurRadius: 12)],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
