import 'package:flutter/material.dart';
import 'modules/insights_module.dart';
import 'modules/admin_stock_page.dart';
import 'modules/users_module.dart';
import 'modules/orders_module.dart';
import 'modules/settings_module.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  static late Function(int) jumpToPage;

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;
  final Color primaryNavy = const Color(0xFF1A237E);

  @override
  void initState() {
    super.initState();
    AdminDashboard.jumpToPage = (index) {
      setState(() {
        _currentIndex = index;
      });
    };
  }

  final List<Widget> _pages = [
    const InsightsModule(),
    const AdminStockModule(),
    const UsersModule(),
    const OrdersModule(),
    const SettingsModule(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Taki navigation bar ke piche content dikhe (Floating effect)
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(15, 0, 15, 20), // Floating Margin
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: primaryNavy.withOpacity(0.15),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            selectedItemColor: primaryNavy,
            unselectedItemColor: Colors.grey.shade400,
            showSelectedLabels: true,
            showUnselectedLabels: false, // Unselected labels chhupa diye taaki clean lage
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 0,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            items: [
              _navItem(Icons.analytics_rounded, "Insights"),
              _navItem(Icons.inventory_2_rounded, "Stock"),
              _navItem(Icons.people_alt_rounded, "Users"),
              _navItem(Icons.receipt_long_rounded, "Orders"),
              _navItem(Icons.settings_suggest_rounded, "Settings"),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _navItem(IconData icon, String label) {
    return BottomNavigationBarItem(
      icon: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Icon(icon),
      ),
      activeIcon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: primaryNavy.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: primaryNavy),
      ),
      label: label,
    );
  }
}