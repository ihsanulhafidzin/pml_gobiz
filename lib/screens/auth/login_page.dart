import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/user_provider.dart';
import '../../utils/helpers.dart';
import '../admin/admin_dashboard.dart';
import '../owner/owner_dashboard.dart';
import '../cabang/cabang_dashboard.dart';
import 'register_owner_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage>
    with SingleTickerProviderStateMixin {
  final email = TextEditingController();
  final password = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscureText = true;
  bool _showPasswordStrength = false;
  bool _isHovered = false;

  // Tandai variabel sebagai nullable terlebih dahulu
  AnimationController? _animationController;
  Animation<double>? _fadeAnimation;
  Animation<Offset>? _slideAnimation;
  Animation<double>? _logoAnimation;
  Animation<double>? _gradientAnimation;
  Animation<Color?>? _colorAnimation;

  @override
  void initState() {
    super.initState();
    
    // Inisialisasi animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Inisialisasi semua animasi
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
      ),
    );

    _logoAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _gradientAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: const Interval(0.2, 0.8, curve: Curves.easeInOut),
      ),
    );

    _colorAnimation = ColorTween(
      begin: const Color(0xFF667EEA),
      end: const Color(0xFF764BA2),
    ).animate(
      CurvedAnimation(
        parent: _animationController!,
        curve: const Interval(0.5, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Mulai animasi
    _animationController!.forward();
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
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
    if (pwd.length >= 6) strength++;
    if (pwd.length >= 8) strength++;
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
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
            ),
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

  Future<void> _handleLogin() async {
    final userState = ref.read(userProvider);

    if (!_formKey.currentState!.validate() || userState.isLoading) {
      return;
    }

    try {
      final res = await ref.read(userProvider.notifier).login(
            email.text.trim(),
            password.text.trim(),
          );

      if (res['success'] != true) {
        if (!mounted) return;
        Helpers.showError(context, res['message']);
        return;
      }

      final user = ref.read(userProvider).user!;

      await _animationController?.reverse();
      await Future.delayed(const Duration(milliseconds: 300));

      if (!mounted) return;

      if (user.role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboard()),
        );
      } else if (user.role == 'owner') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OwnerDashboard()),
        );
      } else if (user.role == 'cabang') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const CabangDashboard()),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Helpers.showError(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProvider);
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Jika animasi belum diinisialisasi, tampilkan loading
    if (_gradientAnimation == null) {
      return Scaffold(
        backgroundColor: Colors.blue.shade50,
        body: Center(
          child: CircularProgressIndicator(
            color: const Color(0xFF667EEA),
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Animated gradient background
          AnimatedBuilder(
            animation: _gradientAnimation!,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF667EEA).withAlpha(25),
                      const Color(0xFF764BA2).withAlpha(25),
                      Colors.transparent,
                    ],
                    stops: [0, _gradientAnimation!.value, 1],
                  ),
                ),
              );
            },
          ),

          // Floating elements
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF667EEA).withAlpha(38),
                    const Color(0xFF764BA2).withAlpha(12),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF764BA2).withAlpha(25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo and title section
                      SizedBox(
                        height: size.height * 0.18,
                        child: Center(
                          child: AnimatedBuilder(
                            animation: _logoAnimation!,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _logoAnimation!.value,
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: const [
                                        Color(0xFF667EEA),
                                        Color(0xFF764BA2),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF667EEA).withAlpha(76),
                                        blurRadius: 30,
                                        offset: const Offset(0, 10),
                                      ),
                                      BoxShadow(
                                        color: const Color(0xFF764BA2).withAlpha(51),
                                        blurRadius: 20,
                                        offset: const Offset(0, -5),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.storefront_rounded,
                                    size: 48,
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Title with gradient
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds),
                        child: Text(
                          'GoBiz Manager',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      Text(
                        'Solusi lengkap manajemen bisnis modern',
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.white70 : Colors.grey.shade700,
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),

                      // Form card
                      SlideTransition(
                        position: _slideAnimation!,
                        child: FadeTransition(
                          opacity: _fadeAnimation!,
                          child: MouseRegion(
                            onEnter: (_) => setState(() => _isHovered = true),
                            onExit: (_) => setState(() => _isHovered = false),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              transform: Matrix4.identity()
                                ..translate(0.0, _isHovered ? -4.0 : 0.0, 0.0),
                              child: Card(
                                elevation: _isHovered ? 20 : 8,
                                shadowColor: const Color(0xFF667EEA).withAlpha(76),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: isDark
                                          ? [
                                              const Color(0xFF1E1B2E),
                                              const Color(0xFF1A1A2E),
                                            ]
                                          : [
                                              Colors.white,
                                              Colors.white,
                                            ],
                                    ),
                                    border: Border.all(
                                      color: const Color(0xFF667EEA).withAlpha(25),
                                      width: 1,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
                                    child: Form(
                                      key: _formKey,
                                      child: Column(
                                        children: [
                                          // Email field
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Email',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark
                                                      ? Colors.white70
                                                      : Colors.grey.shade700,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              TextFormField(
                                                controller: email,
                                                style: TextStyle(
                                                  color: isDark
                                                      ? Colors.white
                                                      : Colors.black,
                                                  fontSize: 16,
                                                ),
                                                decoration: InputDecoration(
                                                  hintText: 'nama@email.com',
                                                  hintStyle: TextStyle(
                                                    color: Colors.grey.shade500,
                                                  ),
fillColor: isDark
                                                      ? Colors.white.withAlpha(12)
                                                      : Colors.grey.shade50,
                                                  border: _inputBorder(
                                                      Colors.transparent),
                                                  enabledBorder: _inputBorder(
                                                    Colors.grey.withAlpha(76),
                                                  ),
                                                  focusedBorder: _inputBorder(
                                                    const Color(0xFF667EEA),
                                                    width: 2,
                                                  ),
                                                  contentPadding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 16,
                                                  ),
                                                ),
                                                keyboardType:
                                                    TextInputType.emailAddress,
                                                validator: (value) {
                                                  if (value == null || value.isEmpty) {
                                                    return 'Email tidak boleh kosong';
                                                  }
                                                  if (!RegExp(
                                                          r'^[^@]+@[^@]+\.[^@]+')
                                                      .hasMatch(value)) {
                                                    return 'Format email tidak valid';
                                                  }
                                                  return null;
                                                },
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 24),

                                          // Password field
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Password',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark
                                                      ? Colors.white70
                                                      : Colors.grey.shade700,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              TextFormField(
                                                controller: password,
                                                onChanged: _onPasswordChanged,
                                                style: TextStyle(
                                                  color: isDark
                                                      ? Colors.white
                                                      : Colors.black,
                                                  fontSize: 16,
                                                ),
                                                obscureText: _obscureText,
                                                decoration: InputDecoration(
                                                  hintText: '••••••••',
                                                  hintStyle: TextStyle(
                                                    color: Colors.grey.shade500,
                                                    letterSpacing: 2,
                                                  ),
                                                  prefixIcon: Icon(
                                                    Icons.lock_rounded,
                                                    color: const Color(0xFF667EEA),
                                                    size: 22,
                                                  ),
                                                  suffixIcon: IconButton(
                                                    icon: Icon(
                                                      _obscureText
                                                          ? Icons
                                                              .visibility_off_rounded
                                                          : Icons.visibility_rounded,
                                                      color: Colors.grey.shade600,
                                                      size: 22,
                                                    ),
                                                    onPressed: () {
                                                      setState(() {
                                                        _obscureText = !_obscureText;
                                                      });
                                                    },
                                                  ),
                                                  filled: true,
                                                  fillColor: isDark
                                                      ? Colors.white.withAlpha(12)
                                                      : Colors.grey.shade50,
                                                  border: _inputBorder(
                                                      Colors.transparent),
                                                  enabledBorder: _inputBorder(
                                                    Colors.grey.withAlpha(76),
                                                  ),
                                                  focusedBorder: _inputBorder(
                                                    const Color(0xFF667EEA),
                                                    width: 2,
                                                  ),
                                                  contentPadding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 16,
                                                  ),
                                                ),
                                                validator: (value) {
                                                  if (value == null || value.isEmpty) {
                                                    return 'Password tidak boleh kosong';
                                                  }
                                                  if (value.length < 6) {
                                                    return 'Minimal 6 karakter';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              _buildPasswordStrengthIndicator(
                                                password.text,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 20),

                                          // Forgot password
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                              onPressed: () {
                                                Helpers.showInfo(
                                                  context,
                                                  'Hubungi admin untuk reset password',
                                                );
                                              },
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                              ),
                                              child: Text(
                                                'Lupa password?',
                                                style: TextStyle(
                                                  color: const Color(0xFF667EEA),
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 24),

                                          // Login button
                                          AnimatedBuilder(
                                            animation: _colorAnimation!,
                                            builder: (context, child) {
                                              return SizedBox(
                                                width: double.infinity,
                                                height: 56,
                                                child: ElevatedButton(
                                                  onPressed: userState.isLoading
                                                      ? null
                                                      : _handleLogin,
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        _colorAnimation!.value,
                                                    foregroundColor: Colors.white,
                                                    elevation: 4,
                                                    shadowColor: const Color(0xFF667EEA)
                                                        .withAlpha(102),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(16),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                      horizontal: 32,
                                                    ),
                                                  ),
                                                  child: userState.isLoading
                                                      ? SizedBox(
                                                          width: 24,
                                                          height: 24,
                                                          child:
                                                              CircularProgressIndicator(
                                                            strokeWidth: 2.5,
                                                            color: Colors.white,
                                                          ),
                                                        )
                                                      : Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Text(
                                                              'Masuk',
                                                              style: TextStyle(
                                                                fontSize: 16,
                                                                fontWeight:
                                                                    FontWeight.w700,
                                                                letterSpacing: 0.5,
                                                              ),
                                                            ),
                                                            const SizedBox(width: 12),
                                                            const Icon(
                                                              Icons
                                                                  .arrow_forward_rounded,
                                                              size: 20,
                                                            ),
                                                          ],
                                                        ),
                                                ),
                                              );
                                            },
                                          ),
                                          const SizedBox(height: 28),

                                          // Divider
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Divider(
                                                  color: Colors.grey.withAlpha(76),
                                                  height: 1,
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                ),
                                                child: Text(
                                                  'atau',
                                                  style: TextStyle(
                                                    color: Colors.grey.shade500,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Divider(
                                                  color: Colors.grey.withAlpha(76),
                                                  height: 1,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 28),

                                          // Register button
                                          SizedBox(
                                            width: double.infinity,
                                            height: 56,
                                            child: OutlinedButton(
                                              onPressed: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        const RegisterOwnerPage(),
                                                  ),
                                                );
                                              },
                                              style: OutlinedButton.styleFrom(
                                                side: BorderSide(
                                                  color: const Color(0xFF667EEA)
                                                      .withAlpha(127),
                                                  width: 1.5,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                ),
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 32,
                                                ),
                                              ),
                                              child: Text(
                                                'Buat akun baru',
                                                style: TextStyle(
                                                  color: const Color(0xFF667EEA),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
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
                      const SizedBox(height: 32),

                      // Footer
                      Text(
                        '© 2024 GoBiz Manager. All rights reserved.',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}