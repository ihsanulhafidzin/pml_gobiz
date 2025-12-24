import 'package:flutter/material.dart';

class EmployeeManagement extends StatelessWidget {
  const EmployeeManagement({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manajemen Karyawan"),
      ),
      body: const Center(
        child: Text("Halaman Manajemen Karyawan"),
      ),
    );
  }
}