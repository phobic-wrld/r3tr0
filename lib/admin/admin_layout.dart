import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/theme_provider.dart';
import '../theme/app_theme.dart';
import 'admin_home.dart';
import 'manage_products.dart';
import 'admin_profile.dart';

class AdminLayout extends ConsumerStatefulWidget {
  const AdminLayout({super.key});

  @override
  ConsumerState<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends ConsumerState<AdminLayout> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const AdminHome(),             // Home / Dashboard
    const ManageProductsPage(),    // CRUD Products
    const AdminProfilePage(),      // Admin Profile
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final accentColor = isDark ? AppTheme.racingRed : AppTheme.blueprintBlue;
    
    return Theme(
      data: isDark ? AppTheme.darkRetroTheme : AppTheme.lightRetroTheme,
      child: Scaffold(
        body: _pages[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          selectedItemColor: accentColor,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Products'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
