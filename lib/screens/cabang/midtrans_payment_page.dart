import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'payment_webview.dart';

class MidtransPaymentPage extends StatefulWidget {
  final dynamic cartState;

  const MidtransPaymentPage({super.key, required this.cartState});

  @override
  State<MidtransPaymentPage> createState() => _MidtransPaymentPageState();
}

class _MidtransPaymentPageState extends State<MidtransPaymentPage> {
  bool loading = true;
  String? redirectUrl;

  @override
  void initState() {
    super.initState();
    createTransaction();
  }

  Future<void> createTransaction() async {
    final url =
        "https://cloud.appwrite.io/v1/functions/69354f140021ed2e3ac8/executions";

    final response = await http.post(
      Uri.parse(url),
      headers: {
        "X-Appwrite-Project": "692e8e79002de592b1cb",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "order_id": "order-${DateTime.now().millisecondsSinceEpoch}",
        "amount": widget.cartState.totalPrice,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["response"]["redirect_url"] != null) {
      setState(() {
        redirectUrl = data["response"]["redirect_url"];
        loading = false;
      });
    } else {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Midtrans Payment")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : redirectUrl == null
          ? const Center(child: Text("Gagal membuat transaksi"))
          : PaymentWebView(url: redirectUrl!),
    );
  }
}
