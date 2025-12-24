import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrisPage extends StatelessWidget {
  final String qrUrl;
  final int amount;

  const QrisPage({
    super.key,
    required this.qrUrl,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("QRIS Payment")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            QrImageView(
              data: qrUrl,
              version: QrVersions.auto,
              size: 260,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 20),
            Text(
              "Total Bayar",
              style: TextStyle(color: Colors.grey[400]),
            ),
            const SizedBox(height: 4),
            Text(
              "Rp $amount",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
