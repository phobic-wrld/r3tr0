import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/theme_provider.dart';
import '../theme/app_theme.dart';
import '../screens/profile_page.dart';
import '../screens/settings_page.dart';
import '../screens/support_page.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final accentColor = isDark ? AppTheme.racingRed : AppTheme.blueprintBlue;

    return Drawer(
      backgroundColor: isDark ? Colors.black : Colors.white,
      child: Column(
        children: [
          DrawerHeader(
            child: Center(
              child: Text(
                'RETRO APP',
                style: GoogleFonts.russoOne(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
            ),
          ),

          ListTile(
            leading: Icon(Icons.person, color: accentColor),
            title: Text(
              'Profile',
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
          ),

          ListTile(
            leading: Icon(Icons.settings, color: accentColor),
            title: Text(
              'Settings',
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),

          ListTile(
            leading: Icon(Icons.help_outline, color: accentColor),
            title: Text(
              'Help & Support',
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SupportPage()),
              );
            },
          ),

          // Dark Mode Toggle in Drawer
          SwitchListTile(
            secondary: Icon(
              isDark ? Icons.dark_mode : Icons.light_mode,
              color: accentColor,
            ),
            title: Text(
              'Dark Mode',
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
            value: isDark,
            activeThumbColor: accentColor,
            onChanged: (value) {
              ref.read(themeProvider.notifier).toggle();
            },
          ),

          const Spacer(),

          ListTile(
            leading: Icon(Icons.logout, color: accentColor),
            title: Text(
              'Logout',
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/login', (route) => false);
              }
            },
          ),
        ],
      ),
    );
  }
}
