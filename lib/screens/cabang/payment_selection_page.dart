import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gobiz/providers/cart_provider.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'payment_webview.dart'; // <- tambahkan ini

class PaymentSelectionPage extends ConsumerWidget {
  const PaymentSelectionPage({super.key});

  Future<void> _startMidtransPayment(
    BuildContext context,
    WidgetRef ref,
    CartState cartState,
  ) async {
    // Tampilkan loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final functionUrl =
          "https://cloud.appwrite.io/v1/functions/6937b554262d23249d2e/executions"; // ganti FUNCTION_ID

      final response = await http.post(
        Uri.parse(functionUrl),
        headers: {
          "Content-Type": "application/json",
          "X-Appwrite-Project":
              "692e8e860006f93e4f1a", // ganti dengan punya kamu
        },
        body: jsonEncode({
          "order_id": "order-${DateTime.now().millisecondsSinceEpoch}",
          "amount": cartState.totalPrice,
          "user_id": "692e8f53002f95e8da27", // isi dari user login kamu
        }),
      );

      Navigator.pop(context); // tutup loading

      if (response.statusCode != 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal memproses pembayaran.")));
        return;
      }

      final data = jsonDecode(response.body);

      if (data is Map && data.containsKey('actions')) {
        final url = data['actions'][1]['url'];

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PaymentWebView(url: url)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Respons Midtrans tidak valid.")),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Terjadi kesalahan: $e")));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartProvider);

    final Color backgroundColor = const Color(0xFF0F1116);
    final Color cardColor = const Color(0xFF1A1D24);
    final Color primaryColor = const Color(0xFF4DA3FF);
    final Color textColor = const Color(0xFFEDEDED);

    final formattedTotal = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(cartState.totalPrice);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        iconTheme: IconThemeData(color: primaryColor),
        title: Text(
          "Pilih Metode Pembayaran",
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              "Silakan pilih metode pembayaran yang ingin digunakan.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[400], fontSize: 16),
            ),
            const SizedBox(height: 30),

            // ===========================
            // TOMBOL MIDTRANS
            // ===========================
            InkWell(
              onTap: () async {
                await _startMidtransPayment(context, ref, cartState);
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withAlpha(38),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.payment_rounded, color: primaryColor, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        "Bayar dengan Midtrans",
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 20,
                      color: Colors.grey[400],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ===========================
            // TOTAL HARGA
            // ===========================
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withAlpha(30),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total Pembayaran",
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    formattedTotal,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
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
