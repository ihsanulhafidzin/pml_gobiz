import 'package:flutter/material.dart';

class BantuanPage extends StatelessWidget {
  const BantuanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Bantuan & Dukungan"),
        backgroundColor: const Color(0xFF1E1E2E),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildFaqItem(
            question: 'Bagaimana cara menambahkan produk baru?',
            answer:
                'Anda dapat menambahkan produk baru melalui menu "Manajemen Inventori" di halaman dashboard, lalu pilih "Tambah Produk".',
          ),
          _buildFaqItem(
            question: 'Di mana saya bisa melihat laporan penjualan?',
            answer:
                'Fitur laporan penjualan saat ini sedang dalam pengembangan dan akan tersedia di pembaruan selanjutnya.',
          ),
          _buildFaqItem(
            question: 'Bagaimana cara mengubah data profil saya?',
            answer:
                'Anda dapat mengubah data profil melalui menu "Pengaturan" > "Profil Akun", lalu tekan tombol "Edit Profil".',
          ),
          _buildFaqItem(
            question: 'Saya lupa password, apa yang harus saya lakukan?',
            answer:
                'Pada halaman login, Anda dapat menggunakan fitur "Lupa Password" untuk mereset password Anda melalui email yang terdaftar.',
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem({required String question, required String answer}) {
    return Card(
      color: const Color(0xFF252525),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        iconColor: Colors.white,
        collapsedIconColor: Colors.white70,
        title: Text(
          question,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w600),
        ),
        children: [
          Padding(
            padding:
                const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 8),
            child: Text(
              answer,
              style: const TextStyle(color: Colors.white70, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
