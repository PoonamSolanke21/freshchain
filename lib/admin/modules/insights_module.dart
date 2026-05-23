import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../admin_dashboard.dart';

class InsightsModule extends StatelessWidget {
  const InsightsModule({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Transform.translate(
                    offset: const Offset(0, -25),
                    child: _buildRealMetrics(),
                  ),
                  _sectionTitle("Inventory Status"),
                  const SizedBox(height: 12),
                  _buildRealStockHealth(),
                  const SizedBox(height: 25),
                  _sectionTitle("Quick Management"),
                  const SizedBox(height: 12),
                  _buildActionGrid(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 60, 25, 40),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E40AF)]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("LIVE DASHBOARD", style: TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 2)),
              Text("FreshChain Pro", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => FirebaseAuth.instance.signOut(),
          )
        ],
      ),
    );
  }

  Widget _buildRealMetrics() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _streamMetric("orders", "Earnings", Icons.account_balance_wallet, Colors.green, isRevenue: true),
          _streamMetric("users", "Users", Icons.people, Colors.blue),
          _streamMetric("orders", "Orders", Icons.shopping_cart, Colors.orange),
        ],
      ),
    );
  }

  Widget _streamMetric(String collection, String label, IconData icon, Color color, {bool isRevenue = false}) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection(collection).snapshots(),
      builder: (context, snapshot) {
        String value = "0";
        if (snapshot.hasData) {
          if (isRevenue) {
            double total = 0;
            for (var doc in snapshot.data!.docs) { total += (doc['totalAmount'] ?? 0); }
            value = "₹${total.toStringAsFixed(0)}";
          } else {
            value = snapshot.data!.docs.length.toString();
          }
        }
        return Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        );
      },
    );
  }

  Widget _buildRealStockHealth() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
        double progress = (count / 50).clamp(0.0, 1.0);
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Inventory Capacity", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text("${(progress * 100).toInt()}%", style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: progress, color: Colors.blue, backgroundColor: Colors.blue.withOpacity(0.1), minHeight: 8, borderRadius: BorderRadius.circular(10)),
              const SizedBox(height: 10),
              Text("Total $count products in system", style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.3,
      children: [
        _actionCard("Manage Stock", Icons.inventory, Colors.indigo, 1),
        _actionCard("Customers", Icons.people_alt, Colors.pink, 2),
        _actionCard("Order Logs", Icons.list_alt, Colors.orange, 3),
        _actionCard("App Settings", Icons.settings, Colors.teal, 4),
      ],
    );
  }

  Widget _actionCard(String title, IconData icon, Color color, int index) {
    return GestureDetector(
      onTap: () => AdminDashboard.jumpToPage(index),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Align(alignment: Alignment.centerLeft, child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))));
}