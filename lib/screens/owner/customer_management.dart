import 'package:flutter/material.dart';

class CustomerManagement extends StatelessWidget {
  const CustomerManagement({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pelanggan"),
      ),
      body: const Center(
        child: Text("Manajemen Pelanggan"),
      ),
    );
  }
}