import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'services/appwrite_service.dart';
import 'screens/auth/login_page.dart';
import 'screens/auth/verify_owner_otp_page.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/owner/owner_dashboard.dart';
import 'screens/cabang/cabang_dashboard.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoBiz',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      home: const LoginPage(),
      routes: {
        '/login': (_) => const LoginPage(),
        '/admin-dashboard': (_) => const AdminDashboard(),
        '/verify-owner-otp': (_) => const VerifyOwnerOtpPage(),
        '/owner-dashboard': (_) => const OwnerDashboard(),
        '/cabang': (_) => const CabangDashboard(),
      },
    );
  }
}
