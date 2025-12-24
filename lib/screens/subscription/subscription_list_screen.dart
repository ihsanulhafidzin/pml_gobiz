import 'package:flutter/material.dart';
import 'package:appwrite/models.dart' as models;
import '../../config/appwrite_client.dart';
import 'add_subscription_screen.dart';
import 'detail_subscription_screen.dart';

class SubscriptionListScreen extends StatefulWidget {
  const SubscriptionListScreen({super.key});

  @override
  State<SubscriptionListScreen> createState() => _SubscriptionListScreenState();
}

class _SubscriptionListScreenState extends State<SubscriptionListScreen> {
  Future<List<models.Document>> getSubscriptions() async {
    final result = await AppwriteClientConfig.database.listDocuments(
      databaseId: '6926d144001b19890cfe',
      collectionId: '6938f22d00129b74b343',
    );

    return result.documents;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Paket Langganan')),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddSubscriptionScreen(),
            ),
          ).then((value) => setState(() {}));
        },
      ),

      body: FutureBuilder<List<models.Document>>(
        future: getSubscriptions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final list = snapshot.data ?? [];

          if (list.isEmpty) {
            return const Center(child: Text("Belum ada paket langganan"));
          }

          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final item = list[i];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(item.data['name']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Harga: Rp ${item.data['price']}"),
                      Text("Durasi: ${item.data['duration']} hari"),
                      Text("Max Tenant: ${item.data['maxTenant']}"),
                    ],
                  ),

                  // 👇 KLIK → DETAIL PAGE
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DetailSubscriptionPage(subscription: item),
                      ),
                    ).then((value) => setState(() {}));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
