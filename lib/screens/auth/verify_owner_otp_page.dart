import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/helpers.dart';

class VerifyOwnerOtpPage extends StatefulWidget {
  const VerifyOwnerOtpPage({super.key});

  @override
  State<VerifyOwnerOtpPage> createState() => _VerifyOwnerOtpPageState();
}

class _VerifyOwnerOtpPageState extends State<VerifyOwnerOtpPage> {
  final _formKey = GlobalKey<FormState>();
  final otpController = TextEditingController();
  bool loading = false;
  Map<String, dynamic>? ownerData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ownerData =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
  }

  Future<void> _verifyOtp() async {
    if (ownerData == null) {
      Helpers.showError(context, 'Data owner tidak ditemukan');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);
    final authService = AuthService();

    try {
      // Ambil user dari database berdasarkan email
      final users = await authService.getUserDataByEmail(ownerData!['email']);
      if (users == null) {
        setState(() => loading = false);
        Helpers.showError(context, 'User tidak ditemukan');
        return;
      }

      final savedOtp = users.data['otp']?.toString();
      final inputOtp = otpController.text.trim();

      if (savedOtp != inputOtp) {
        setState(() => loading = false);
        Helpers.showError(context, 'OTP salah');
        return;
      }

      // OTP benar, update emailVerified true
      await authService.markEmailVerified(users.$id);

      setState(() => loading = false);
      Helpers.showSuccess(context, 'Email berhasil diverifikasi!');

      // Arahkan ke halaman login setelah OTP berhasil
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (e) {
      setState(() => loading = false);
      Helpers.showError(context, 'Terjadi kesalahan: $e');
    }
  }

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFF667EEA);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi OTP'),
        backgroundColor: primary,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Text(
                        'Masukkan kode OTP 6 digit yang dikirim ke email Anda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: InputDecoration(
                          labelText: 'Kode OTP',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'OTP wajib diisi';
                          if (v.length != 6) return 'OTP harus 6 digit';
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: loading ? null : _verifyOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                )
                              : const Text(
                                  'Verifikasi OTP',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () async {
                          if (ownerData == null) return;
                          setState(() => loading = true);
                          final authService = AuthService();
                          await authService.sendOtpToEmail(ownerData!['email']);
                          setState(() => loading = false);
                          Helpers.showSuccess(
                            context,
                            'Kode OTP baru berhasil dikirim ke email',
                          );
                        },
                        child: const Text('Kirim ulang OTP'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
