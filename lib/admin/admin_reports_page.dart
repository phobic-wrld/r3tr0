import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  int _totalSales = 0;
  int _totalOrders = 0;
  int _totalProducts = 0;
  int _totalUsers = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      // Get total orders
      final ordersSnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .get();
      final orders = ordersSnapshot.docs;

      // Calculate total sales from orders - use totalPrice (server creates this)
      int totalSales = 0;
      for (var order in orders) {
        final data = order.data();
        // Support both totalPrice and totalAmount for backward compatibility
        final total =
            data['totalPrice'] ?? data['totalAmount'] ?? data['total'] ?? 0;
        totalSales += (total is int)
            ? total
            : (total is double)
            ? total.toInt()
            : 0;
      }

      // Get total products
      final productsSnapshot = await FirebaseFirestore.instance
          .collection('products')
          .get();
      final products = productsSnapshot.docs;

      // Get total users
      final usersSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .get();
      final users = usersSnapshot.docs;

      if (mounted) {
        setState(() {
          _totalSales = totalSales;
          _totalOrders = orders.length;
          _totalProducts = products.length;
          _totalUsers = users.length;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _generatePdfReport() async {
    final pdf = pw.Document();

    // Get orders for the report
    final ordersSnapshot = await FirebaseFirestore.instance
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get();

    final orders = ordersSnapshot.docs;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  'RETRO MOTORSPORTS',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  'SALES REPORT',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  'Generated: ${DateTime.now().toString().split('.')[0]}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
              pw.Divider(),
              pw.SizedBox(height: 16),

              // Summary Stats
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildPdfStatBox(
                    'Total Sales',
                    'KES ${_totalSales.toString()}',
                  ),
                  _buildPdfStatBox('Total Orders', _totalOrders.toString()),
                  _buildPdfStatBox('Products', _totalProducts.toString()),
                  _buildPdfStatBox('Users', _totalUsers.toString()),
                ],
              ),
              pw.SizedBox(height: 24),

              // Orders Table
              pw.Text(
                'Recent Orders',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),

              pw.TableHelper.fromTextArray(
                headers: ['Order ID', 'Total', 'Status', 'Date'],
                data: orders.map((order) {
                  final data = order.data();
                  final date = data['createdAt'] != null
                      ? (data['createdAt'] as Timestamp)
                            .toDate()
                            .toString()
                            .split('.')[0]
                      : 'N/A';
                  // Use totalPrice (server creates this field)
                  final total =
                      data['totalPrice'] ??
                      data['totalAmount'] ??
                      data['total'] ??
                      0;
                  return [
                    order.id.substring(0, 8),
                    'KES $total',
                    data['status'] ?? 'pending',
                    date,
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellAlignment: pw.Alignment.center,
                cellPadding: const pw.EdgeInsets.all(4),
              ),
            ],
          );
        },
      ),
    );

    // Show print dialog
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  pw.Widget _buildPdfStatBox(String title, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(title, style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        title: Text(
          "TELEMETRY",
          style: GoogleFonts.russoOne(letterSpacing: 2, color: primary),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: primary),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Download PDF Report',
            onPressed: _generatePdfReport,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _isLoading = true;
              });
              _loadStats();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Overview Stats
                  Text(
                    "OVERVIEW",
                    style: GoogleFonts.russoOne(
                      fontSize: 18,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.3,
                    children: [
                      _StatCard(
                        title: "TOTAL SALES",
                        value: "KES $_totalSales",
                        icon: Icons.attach_money,
                        color: primary,
                        isDark: isDark,
                      ),
                      _StatCard(
                        title: "TOTAL ORDERS",
                        value: _totalOrders.toString(),
                        icon: Icons.receipt_long,
                        color: Colors.orange,
                        isDark: isDark,
                      ),
                      _StatCard(
                        title: "PRODUCTS",
                        value: _totalProducts.toString(),
                        icon: Icons.inventory,
                        color: Colors.blue,
                        isDark: isDark,
                      ),
                      _StatCard(
                        title: "USERS",
                        value: _totalUsers.toString(),
                        icon: Icons.people,
                        color: Colors.green,
                        isDark: isDark,
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Recent Orders Section
                  Text(
                    "RECENT ORDERS",
                    style: GoogleFonts.russoOne(
                      fontSize: 18,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _RecentOrdersSection(isDark: isDark, primary: primary),

                  const SizedBox(height: 32),

                  // Top Products Section
                  Text(
                    "TOP PRODUCTS",
                    style: GoogleFonts.russoOne(
                      fontSize: 18,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _TopProductsSection(isDark: isDark, primary: primary),
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.russoOne(
                  fontSize: 18,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              Text(
                title,
                style: GoogleFonts.shareTechMono(
                  fontSize: 10,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentOrdersSection extends StatelessWidget {
  final bool isDark;
  final Color primary;

  const _RecentOrdersSection({required this.isDark, required this.primary});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'No orders yet',
                style: GoogleFonts.shareTechMono(
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ),
            ),
          );
        }

        final orders = snapshot.data!.docs;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: orders.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              color: isDark ? Colors.white12 : Colors.black12,
            ),
            itemBuilder: (context, index) {
              final order = orders[index].data() as Map<String, dynamic>;
              final status = order['status'] ?? 'pending';

              Color statusColor;
              switch (status) {
                case 'delivered':
                  statusColor = Colors.green;
                  break;
                case 'paid':
                  statusColor = Colors.green;
                  break;
                case 'shipped':
                  statusColor = Colors.blue;
                  break;
                default:
                  statusColor = Colors.orange;
              }

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: primary.withOpacity(0.1),
                  child: Icon(Icons.receipt, color: primary, size: 20),
                ),
                title: Text(
                  'Order #${orders[index].id.substring(0, 8)}',
                  style: GoogleFonts.russoOne(
                    fontSize: 12,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                subtitle: Text(
                  // Use totalPrice (server creates this field)
                  'KES ${order['totalPrice'] ?? order['totalAmount'] ?? order['total'] ?? 0}',
                  style: GoogleFonts.shareTechMono(
                    fontSize: 11,
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: GoogleFonts.shareTechMono(
                      fontSize: 10,
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _TopProductsSection extends StatelessWidget {
  final bool isDark;
  final Color primary;

  const _TopProductsSection({required this.isDark, required this.primary});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'No products yet',
                style: GoogleFonts.shareTechMono(
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ),
            ),
          );
        }

        final products = snapshot.data!.docs;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              color: isDark ? Colors.white12 : Colors.black12,
            ),
            itemBuilder: (context, index) {
              final product = products[index].data() as Map<String, dynamic>;
              final stock = product['stock'] ?? 0;

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: primary.withOpacity(0.1),
                  child: Icon(Icons.inventory_2, color: primary, size: 20),
                ),
                title: Text(
                  product['name'] ?? 'Unknown',
                  style: GoogleFonts.russoOne(
                    fontSize: 12,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                subtitle: Text(
                  'KES ${product['price'] ?? 0}',
                  style: GoogleFonts.shareTechMono(
                    fontSize: 11,
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: (stock > 10 ? Colors.green : Colors.orange)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$stock in stock',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 10,
                      color: stock > 10 ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
