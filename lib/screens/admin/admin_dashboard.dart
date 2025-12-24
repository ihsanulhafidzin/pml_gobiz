// lib/screens/admin/admin_dashboard.dart
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../subscription/subscription_list_screen.dart';
import '../admin/user_list_page.dart';
import '../auth/login_page.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Langsung navigasi ke LoginPage dulu
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              }

              // Logout dijalankan di background
              auth
                  .logout()
                  .then((_) {
                    debugPrint("Logout selesai di background");
                  })
                  .catchError((e) {
                    debugPrint("Logout error: $e");
                  });
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Menu Admin",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: const Icon(Icons.people),
              title: const Text("Manajemen User"),
              subtitle: const Text("Kelola akun, role, dan akses pengguna"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UserListPage()),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Atur Langganan"),
              subtitle: const Text("Konfigurasi paket dan fitur subscription"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SubscriptionListScreen(),
                  ),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.subscriptions),
              title: const Text("Management Langganan"),
              subtitle: const Text("Lihat status langganan semua tenant"),
              onTap: () {
                // TODO: navigasi ke monitoring langganan
              },
            ),
          ),
        ],
      ),
    );
  }
}
