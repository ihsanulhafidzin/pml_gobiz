import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gobiz/screens/cabang/laporan_page.dart';
import '../../models/product_model.dart';
import '../../providers/user_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import 'payment_page.dart';
import 'settings_page.dart';

class CabangDashboard extends ConsumerWidget {
  const CabangDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // === THEME BLUE NEO DARK ===
    final Color backgroundColor = const Color(0xFF0F1116); // Deep navy black
    final Color cardColor = const Color(0xFF1A1D24); // Dark surface card
    final Color primaryColor = const Color(0xFF4DA3FF); // Soft Electric Blue
    final Color textColor = const Color(0xFFEDEDED); // Light text

    final productState = ref.watch(productProvider);
    final cartState = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final userState = ref.watch(userProvider);

    String dashboardTitle = "Point of Sale";
    if (userState.user != null) {
      dashboardTitle =
          userState.user!.branchName ??
          userState.user!.companyName ??
          dashboardTitle;
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          dashboardTitle,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        backgroundColor: cardColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.assessment, color: primaryColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LaporanPage()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.settings_outlined, color: primaryColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          Expanded(
            child: productState.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : productState.error != null
                ? Center(
                    child: Text(
                      "Error: ${productState.error}",
                      style: TextStyle(color: textColor),
                    ),
                  )
                : RefreshIndicator(
                    color: primaryColor,
                    backgroundColor: cardColor,
                    onRefresh: () =>
                        ref.read(productProvider.notifier).fetchProducts(),
                    child: _buildGroupedProductList(
                      context,
                      productState.products,
                      cartNotifier,
                      primaryColor,
                      cardColor,
                      textColor,
                    ),
                  ),
          ),
          _buildCartSummary(
            context,
            cartState,
            cartNotifier,
            primaryColor,
            cardColor,
            textColor,
          ),
        ],
      ),
    );
  }

  // =============================================================
  // GROUP PRODUCT LIST
  // =============================================================
  Widget _buildGroupedProductList(
    BuildContext context,
    List<ProductModel> products,
    CartNotifier cartNotifier,
    Color primaryColor,
    Color cardColor,
    Color textColor,
  ) {
    final Map<String, List<ProductModel>> grouped = {};

    for (var p in products) {
      (grouped[p.category] ??= []).add(p);
    }

    final categories = grouped.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Text(
                cat,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            SizedBox(
              height: 260,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: grouped[cat]!.length,
                itemBuilder: (context, i) {
                  return _buildProductCard(
                    context,
                    grouped[cat]![i],
                    cartNotifier,
                    primaryColor,
                    cardColor,
                    textColor,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // =============================================================
  // PRODUCT CARD
  // =============================================================
  Widget _buildProductCard(
    BuildContext context,
    ProductModel product,
    CartNotifier cartNotifier,
    Color primaryColor,
    Color cardColor,
    Color textColor,
  ) {
    return Container(
      width: 175,
      margin: const EdgeInsets.only(right: 14),
      child: Card(
        color: cardColor,
        elevation: 6,
        shadowColor: primaryColor.withAlpha(38),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => cartNotifier.addProduct(product),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              SizedBox(
                height: 140,
                width: double.infinity,
                child: product.imageUrl != null
                    ? Image.network(product.imageUrl!, fit: BoxFit.cover)
                    : Center(
                        child: Icon(
                          Icons.image,
                          size: 50,
                          color: Colors.grey[600],
                        ),
                      ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                child: Text(
                  product.productName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: textColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  "Rp ${product.price.toInt()}",
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: primaryColor,
                    child: const Icon(Icons.add, size: 20, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =============================================================
  // CART SUMMARY (BOTTOM SHEET STYLE)
  // =============================================================
  Widget _buildCartSummary(
    BuildContext context,
    CartState cart,
    CartNotifier cartNotifier,
    Color primaryColor,
    Color cardColor,
    Color textColor,
  ) {
    if (cart.items.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(26),
          topRight: Radius.circular(26),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withAlpha(38),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Pesanan Saat Ini",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 120,
              child: ListView.builder(
                itemCount: cart.items.length,
                itemBuilder: (context, index) {
                  final item = cart.items[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: item.product.imageUrl != null
                          ? Image.network(
                              item.product.imageUrl!,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 50,
                              height: 50,
                              color: Colors.grey[700],
                              child: const Icon(
                                Icons.image_outlined,
                                color: Colors.white,
                              ),
                            ),
                    ),
                    title: Text(
                      item.product.productName,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      "Rp ${item.product.price * item.quantity}",
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            color: Colors.grey,
                          ),
                          onPressed: () =>
                              cartNotifier.decreaseProduct(item.product),
                        ),
                        Text(
                          "${item.quantity}x",
                          style: TextStyle(color: textColor),
                        ),
                        IconButton(
                          icon: Icon(Icons.add_circle, color: primaryColor),
                          onPressed: () =>
                              cartNotifier.addProduct(item.product),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const Divider(color: Colors.grey, height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total:",
                  style: TextStyle(color: textColor, fontSize: 18),
                ),
                Text(
                  "Rp ${cart.totalPrice}",
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PaymentInvoicePage(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.payment, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    "Lanjutkan ke Pembayaran",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
