import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';

import 'auth/login_page.dart';
import 'auth/signup_page.dart';

import 'layout/main_layout.dart';
import 'admin/admin_layout.dart';

import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ProviderScope(child: RetroApp()));
}

class RetroApp extends ConsumerWidget {
  const RetroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Retro Motorsports',
      theme: AppTheme.lightRetroTheme,
      darkTheme: AppTheme.darkRetroTheme,
      themeMode: themeMode,
      home: const AuthWrapper(),
      routes: {
        '/login': (_) => const LoginPage(),
        '/signup': (_) => const SignupPage(),
        '/main': (_) => const MainLayout(),
        '/admin': (_) => const AdminLayout(),
      },
    );
  }
}

/// 🔐 Handles role-based routing
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFFE63946)),
            ),
          );
        }

        final user = snapshot.data;
        if (user == null) return const LoginPage();

        return FutureBuilder<String>(
          future: AuthService().getUserRole(user.uid),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(color: Color(0xFFE63946)),
                ),
              );
            }

            final role = roleSnapshot.data ?? 'user';

            return role == 'admin' ? const AdminLayout() : const MainLayout();
          },
        );
      },
    );
  }
}
