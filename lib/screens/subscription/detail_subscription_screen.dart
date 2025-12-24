// lib/screens/subscription/detail_subscription_page.dart

import 'package:flutter/material.dart';
import 'package:appwrite/models.dart' as models;
import '../../config/appwrite_client.dart';
import 'edit_subscription_screen.dart';

class DetailSubscriptionPage extends StatelessWidget {
  final models.Document subscription;

  const DetailSubscriptionPage({super.key, required this.subscription});

  Future<void> _deleteSubscription(BuildContext context) async {
    try {
      await AppwriteClientConfig.database.deleteDocument(
        databaseId: '6926d144001b19890cfe', // ganti jika perlu
        collectionId: '6938f22d00129b74b343', // ganti jika perlu
        documentId: subscription.$id,
      );

      if (Navigator.of(context).canPop()) Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paket langganan berhasil dihapus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal hapus: $e')));
    }
  }

  void _onEdit(BuildContext context) async {
    final result = await Navigator.push<bool?>(
      context,
      MaterialPageRoute(
        builder: (_) => EditSubscriptionScreen(subscription: subscription),
      ),
    );

    if (result == true && Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true); // beri sinyal ke list untuk refresh
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = subscription.data;
    return Scaffold(
      appBar: AppBar(
        title: Text(data['name'] ?? 'Detail Paket'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _onEdit(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () {
              showDialog<bool>(
                context: context,
                builder: (dialogCtx) => AlertDialog(
                  title: const Text('Hapus Paket'),
                  content: const Text('Yakin ingin menghapus paket ini?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogCtx).pop(false),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(dialogCtx).pop(true),
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              ).then((confirm) {
                if (confirm == true) _deleteSubscription(context);
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(
              'Nama: ${data['name'] ?? '-'}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              'Harga: Rp ${data['price'] ?? '-'}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Durasi: ${data['duration'] ?? '-'} hari',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Max Tenant: ${data['maxTenant'] ?? '-'}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            const Text(
              'Deskripsi:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(data['description'] ?? '-'),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Tutup'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
