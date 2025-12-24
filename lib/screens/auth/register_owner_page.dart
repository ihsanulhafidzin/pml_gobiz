import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/helpers.dart';

class RegisterOwnerPage extends StatefulWidget {
  const RegisterOwnerPage({super.key});

  @override
  State<RegisterOwnerPage> createState() => _RegisterOwnerPageState();
}

class _RegisterOwnerPageState extends State<RegisterOwnerPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final companyNameController = TextEditingController();
  final companyAddressController = TextEditingController();

  bool loading = false;
  bool _obscureText = true;
  bool _showPasswordStrength = false;

  AnimationController? _animationController;
  Animation<double>? _fadeAnimation;
  Animation<Offset>? _slideAnimation;
  Animation<Color?>? _buttonColorAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController!,
            curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
          ),
        );

    _buttonColorAnimation =
        ColorTween(
          begin: const Color(0xFF667EEA),
          end: const Color(0xFF764BA2),
        ).animate(
          CurvedAnimation(
            parent: _animationController!,
            curve: const Interval(0.5, 1.0, curve: Curves.easeInOut),
          ),
        );

    _animationController!.forward();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    companyNameController.dispose();
    companyAddressController.dispose();
    _animationController?.dispose();
    super.dispose();
  }

  void _onPasswordChanged(String value) {
    setState(() {
      _showPasswordStrength = value.isNotEmpty;
    });
  }

  Widget _buildPasswordStrengthIndicator(String pwd) {
    if (!_showPasswordStrength || pwd.isEmpty) return const SizedBox.shrink();

    int strength = 0;
    if (pwd.length >= 8) strength++;
    if (pwd.length >= 10) strength++;
    if (RegExp(r'[A-Z]').hasMatch(pwd)) strength++;
    if (RegExp(r'[0-9]').hasMatch(pwd)) strength++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(pwd)) strength++;

    Color color = const Color(0xFFEF4444);
    String text = 'Lemah';
    if (strength >= 4) {
      color = const Color(0xFF10B981);
      text = 'Kuat';
    } else if (strength >= 2) {
      color = const Color(0xFFF59E0B);
      text = 'Sedang';
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: strength / 5,
                    backgroundColor: Colors.grey.withAlpha(51),
                    color: color,
                    minHeight: 6,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$strength/5 kriteria terpenuhi',
            style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _inputBorder(Color color, {double width = 1.5}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
        gapPadding: 0,
      );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);
    final authService = AuthService();

    try {
      // Register user terlebih dahulu
      final result = await authService.registerOwner(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        companyName: companyNameController.text.trim(),
        companyAddress: companyAddressController.text.trim(),
      );

      if (!result['success']) {
        setState(() => loading = false);
        Helpers.showError(context, result['message']);
        return;
      }

      final email = emailController.text.trim();

      // Kirim OTP ke email user setelah register berhasil
      final otpResult = await authService.sendOtpToEmail(email);

      setState(() => loading = false);

      if (otpResult['success'] == true) {
        // Navigasi ke halaman verifikasi OTP
        Navigator.pushNamed(
          context,
          '/verify-owner-otp',
          arguments: {
            'name': nameController.text.trim(),
            'email': email,
            'password': passwordController.text,
            'companyName': companyNameController.text.trim(),
            'companyAddress': companyAddressController.text.trim(),
          },
        );
      } else {
        Helpers.showError(context, otpResult['message']);
      }
    } catch (e) {
      setState(() => loading = false);
      Helpers.showError(context, 'Terjadi kesalahan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFF667EEA);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: SlideTransition(
              position: _slideAnimation!,
              child: FadeTransition(
                opacity: _fadeAnimation!,
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          const Text(
                            'Daftar Owner',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: 'Nama Lengkap',
                              border: _inputBorder(primary),
                            ),
                            validator: (v) => v == null || v.isEmpty
                                ? 'Nama wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              border: _inputBorder(primary),
                            ),
                            validator: (v) => v == null || v.isEmpty
                                ? 'Email wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: passwordController,
                            obscureText: _obscureText,
                            onChanged: _onPasswordChanged,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              border: _inputBorder(primary),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureText
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: () {
                                  setState(() => _obscureText = !_obscureText);
                                },
                              ),
                            ),
                            validator: (v) => v == null || v.isEmpty
                                ? 'Password wajib diisi'
                                : null,
                          ),
                          _buildPasswordStrengthIndicator(
                            passwordController.text,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: companyNameController,
                            decoration: InputDecoration(
                              labelText: 'Nama Perusahaan',
                              border: _inputBorder(primary),
                            ),
                            validator: (v) => v == null || v.isEmpty
                                ? 'Nama perusahaan wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: companyAddressController,
                            decoration: InputDecoration(
                              labelText: 'Alamat Perusahaan',
                              border: _inputBorder(primary),
                            ),
                            validator: (v) => v == null || v.isEmpty
                                ? 'Alamat perusahaan wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: AnimatedBuilder(
                              animation: _buttonColorAnimation!,
                              builder: (context, child) {
                                return ElevatedButton(
                                  onPressed: loading ? null : _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        _buttonColorAnimation!.value,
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
                                          'Daftar Owner',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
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
