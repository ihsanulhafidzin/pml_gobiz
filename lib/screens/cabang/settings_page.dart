import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';
import '../auth/login_page.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1116), // Deep navy background

      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1D24),
        elevation: 0,
        title: const Text(
          'Pengaturan',
          style: TextStyle(
            color: Color(0xFF4DA3FF), // Neon Blue
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _menuCard(
              icon: Icons.bar_chart,
              title: 'Laporan',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Halaman Laporan belum dibuat.'),
                ));
              },
            ),

            _menuCard(
              icon: Icons.person,
              title: 'Profil',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Halaman Profil belum dibuat.'),
                ));
              },
            ),

            _menuCard(
              icon: Icons.help_outline,
              title: 'Bantuan & Dukungan',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Halaman Bantuan belum dibuat.'),
                ));
              },
            ),

            _menuCard(
              icon: Icons.info_outline,
              title: 'Tentang Aplikasi',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Halaman Tentang Aplikasi belum dibuat.'),
                ));
              },
            ),

            const SizedBox(height: 20),

            // Logout
            _logoutCard(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4DA3FF).withAlpha(45),
            blurRadius: 16,
            spreadRadius: -2,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF4DA3FF), size: 26),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Color(0xFF4DA3FF),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _logoutCard(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.red.withAlpha(25),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.red.withAlpha(102)),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withAlpha(76),
            blurRadius: 12,
            spreadRadius: -2,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListTile(
        leading: const Icon(Icons.logout, color: Colors.red),
        title: const Text(
          'Logout',
          style: TextStyle(
            color: Colors.red,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.red),
        onTap: () async {
          await ref.read(userProvider.notifier).logout();
          if (!context.mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        },
      ),
    );
  }
}
