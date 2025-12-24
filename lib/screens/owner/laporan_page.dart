import 'package:flutter/material.dart';

class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Laporan"),
        backgroundColor: const Color(0xFF1E1E2E),
      ),
      body: const Center(
        child: Text(
          "Halaman Laporan",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
