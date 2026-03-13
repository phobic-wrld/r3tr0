import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

import 'manage_products.dart';
import 'admin_orders.dart';
import 'admin_profile.dart';
import 'admin_messages_screen.dart';
import 'admin_reports_page.dart';

class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF4F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "COMMAND CENTER",
          style: GoogleFonts.russoOne(
            letterSpacing: 2,
            color: primary,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new),
            color: Colors.red,
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatsGrid(context, isDark, primary),
            const SizedBox(height: 30),
            Text(
              "SYSTEM MODULES",
              style: GoogleFonts.russoOne(
                fontSize: 18,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            _buildNavSection(context),
          ],
        ),
      ),
    );
  }

  // ================= REAL-TIME STATS =================

  Widget _buildStatsGrid(
      BuildContext context, bool isDark, Color primary) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('orders').snapshots(),
      builder: (context, orderSnapshot) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('products').snapshots(),
          builder: (context, productSnapshot) {
            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('support_tickets').snapshots(),
              builder: (context, messageSnapshot) {
                if (!orderSnapshot.hasData ||
                    !productSnapshot.hasData ||
                    !messageSnapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                double totalSales = 0;
                int activeOrders = 0;

                for (var doc in orderSnapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  final status = data['status'] ?? '';
                  // Server creates totalPrice, not totalAmount
                  final amount = (data['totalPrice'] ?? data['totalAmount'] ?? 0).toDouble();

                  // Count as completed sales when status is 'paid' or 'delivered'
                  if (status == "paid" || status == "delivered") {
                    totalSales += amount;
                  }

                  // Count as active orders when status is 'pending' or 'paid' (not delivered/failed)
                  if (status == "pending" || status == "paid") {
                    activeOrders++;
                  }
                }

                int lowStockCount = 0;
                for (var doc in productSnapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  final stock = data['stock'] ?? 0;
                  if (stock < 5) lowStockCount++;
                }

                int unreadMessages = 0;
                for (var doc in messageSnapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  if (data['read'] == false) unreadMessages++;
                }

                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.4,
                  children: [
                    _statCard(
                      "TOTAL SALES",
                      "KES ${totalSales.toStringAsFixed(0)}",
                      Icons.attach_money,
                      primary,
                      isDark,
                    ),
                    _statCard(
                      "ACTIVE ORDERS",
                      activeOrders.toString(),
                      Icons.local_shipping,
                      Colors.orange,
                      isDark,
                    ),
                    _statCard(
                      "STOCK ALERT",
                      lowStockCount.toString(),
                      Icons.warning_amber,
                      Colors.red,
                      isDark,
                    ),
                    _statCard(
                      "NEW MSGS",
                      unreadMessages.toString(),
                      Icons.mail_outline,
                      Colors.blue,
                      isDark,
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _statCard(String title, String value,
      IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E1E1E), const Color(0xFF121212)]
              : [Colors.white, const Color(0xFFEAF0FF)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.russoOne(
                  fontSize: 20,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              Text(
                title,
                style: GoogleFonts.shareTechMono(
                  fontSize: 11,
                  color:
                      isDark ? Colors.white54 : Colors.black54,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= NAVIGATION =================

  Widget _buildNavSection(BuildContext context) {
    return Column(
      children: [
        _buildNavTile(
          context,
          "INVENTORY",
          "Manage Products & Stock",
          Icons.inventory_2_outlined,
          Colors.green,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ManageProductsPage(), // ❌ removed const
            ),
          ),
        ),
        _buildNavTile(
          context,
          "PIT LANE",
          "Active Orders & Status",
          Icons.receipt_long,
          Colors.orange,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AdminOrdersPage(), // ❌ removed const
            ),
          ),
        ),
        _buildNavTile(
          context,
          "COMMS LINK",
          "User Messages & Support",
          Icons.headset_mic,
          Colors.blue,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AdminMessagesScreen(), // ❌ removed const
            ),
          ),
        ),
        _buildNavTile(
          context,
          "TELEMETRY",
          "Sales Reports & Analytics",
          Icons.bar_chart,
          Colors.purple,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AdminReportsPage(), // ❌ removed const
            ),
          ),
        ),
        _buildNavTile(
          context,
          "ADMIN ID",
          "Profile & Access",
          Icons.admin_panel_settings,
          Colors.red,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AdminProfilePage(), // ❌ removed const
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: isDark ? const Color(0xFF121212) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: color, width: 4),
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.russoOne(
                          fontSize: 16,
                          color:
                              isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.shareTechMono(
                          fontSize: 12,
                          color: isDark
                              ? Colors.grey
                              : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: isDark
                      ? Colors.white24
                      : Colors.black26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
