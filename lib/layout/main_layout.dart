import 'package:flutter/material.dart';
import '../screens/home_page.dart';
import '../screens/shop_page.dart';
import '../screens/cart_page.dart';
import '../screens/profile_page.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  // We maintain a shared cart here for all pages
  final Map<String, int> _cartItems = {}; // productId -> quantity

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const HomePage(),
      ShopPage(cartItems: _cartItems), // Pass cart map
      CartPage(cartItems: _cartItems), // Pass same cart map
      const ProfilePage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Bottom Navigation Bar colors
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFFE63946) : const Color(0xFF0056D2);

    return Scaffold(
      body: _pages[_currentIndex], // Display selected page

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(color: borderColor, width: 2.0),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          elevation: 0,
          backgroundColor: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
          selectedItemColor: Theme.of(context).primaryColor,
          unselectedItemColor: isDark ? Colors.white24 : Colors.grey,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.speed),
              label: 'HOME',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view),
              label: 'SHOP',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              label: 'CART',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.badge_outlined),
              label: 'PROFILE',
            ),
          ],
        ),
      ),
    );
  }
}
