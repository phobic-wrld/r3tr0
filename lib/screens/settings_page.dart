import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/theme_provider.dart';
import '../theme/app_theme.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final accentColor =
        isDark ? AppTheme.racingRed : AppTheme.blueprintBlue;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'SETTINGS',
          style: GoogleFonts.russoOne(letterSpacing: 2),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // =========================
          // APPEARANCE
          // =========================
          _buildSectionTitle('APPEARANCE', accentColor),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.carbonGrey : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isDark ? Icons.dark_mode : Icons.light_mode,
                  color: accentColor,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dark Mode',
                        style: GoogleFonts.russoOne(
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        isDark ? 'Street Mode' : 'Garage Mode',
                        style: GoogleFonts.shareTechMono(
                          color:
                              isDark ? Colors.white54 : Colors.black45,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: isDark,
                  onChanged: (value) {
                    ref.read(themeProvider.notifier).toggle();
                  },
                  activeThumbColor: accentColor,
                  activeTrackColor:
                      accentColor.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // =========================
          // ACCOUNT
          // =========================
          _buildSectionTitle('ACCOUNT', accentColor),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.carbonGrey : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.3),
              ),
            ),
            child: ListTile(
              leading: Icon(Icons.logout, color: accentColor),
              title: Text(
                'Logout',
                style: GoogleFonts.shareTechMono(
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                color:
                    isDark ? Colors.white38 : Colors.black26,
                size: 16,
              ),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
              },
            ),
          ),

          const SizedBox(height: 32),

          // =========================
          // PAYMENTS
          // =========================
          _buildSectionTitle('PAYMENTS', accentColor),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.carbonGrey : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.3),
              ),
            ),
            child: ListTile(
              leading: Icon(Icons.payment, color: accentColor),
              title: Text(
                'Payment Methods',
                style: GoogleFonts.shareTechMono(
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              subtitle: Text(
                'Manage your payment options',
                style: GoogleFonts.shareTechMono(
                  color:
                      isDark ? Colors.white54 : Colors.black45,
                  fontSize: 12,
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                color:
                    isDark ? Colors.white38 : Colors.black26,
                size: 16,
              ),
              onTap: () {
                Navigator.pushNamed(context, '/payment');
              },
            ),
          ),

          const SizedBox(height: 32),

          // =========================
          // NAVIGATION
          // =========================
          _buildSectionTitle('NAVIGATION', accentColor),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context)
                    .popUntil((route) => route.isFirst);
              },
              icon: const Icon(Icons.home),
              label: Text(
                'BACK TO HOME',
                style:
                    GoogleFonts.russoOne(letterSpacing: 2),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
      String title, Color accentColor) {
    return Text(
      title,
      style: GoogleFonts.russoOne(
        color: accentColor,
        letterSpacing: 2,
        fontSize: 14,
      ),
    );
  }
}
