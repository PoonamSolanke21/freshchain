import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrdersModule extends StatelessWidget {
  const OrdersModule({super.key});

  final Color primaryNavy = const Color(0xFF1A237E);
  final Color accentBlue = const Color(0xFF2979FF);
  final Color surfaceGray = const Color(0xFFF0F2F5);

  void _updateStatus(BuildContext context, String orderId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).update({'status': newStatus});
    } catch (e) {
      debugPrint("Update Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceGray,
      appBar: AppBar(
        title: Text("Order Management",
            style: TextStyle(color: primaryNavy, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(icon: Icon(Icons.filter_list, color: primaryNavy), onPressed: () {}),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var orderDoc = snapshot.data!.docs[index];
              var data = orderDoc.data() as Map<String, dynamic>;
              String status = data['status'] ?? "Pending";

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))
                  ],
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.all(16),
                  shape: const RoundedRectangleBorder(side: BorderSide.none),
                  leading: _buildStatusIcon(status),
                  title: Text("#${orderDoc.id.substring(0, 8).toUpperCase()}",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text("Total Amount: ₹${data['totalAmount']}",
                        style: TextStyle(color: accentBlue, fontWeight: FontWeight.w600)),
                  ),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: surfaceGray.withOpacity(0.3),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
                      ),
                      child: Column(
                        children: [
                          _buildItemCard(data),
                          const SizedBox(height: 20),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _buildInfoBlock("CUSTOMER", data['userName'] ?? "Guest", Icons.person_pin)),
                              Expanded(child: _buildInfoBlock("METHOD", "E-Wallet", Icons.account_balance_wallet)),
                            ],
                          ),
                          const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Divider(height: 1)),
                          if (status != "Delivered")
                            _buildActionRow(context, orderDoc.id)
                          else
                            _buildSuccessTag(),
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusIcon(String status) {
    Color color = status == "Delivered" ? Colors.green : (status == "Shipped" ? Colors.orange : Colors.blue);
    return Container(
      height: 50, width: 50,
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(16)),
      child: Icon(Icons.local_shipping_outlined, color: color),
    );
  }

  Widget _buildItemCard(Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(data['productImage'] ?? '', height: 60, width: 60, fit: BoxFit.cover),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['productName'] ?? "Product", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text("${data['selectedWeight']} | Qty: ${data['quantity']}", style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
          Text("₹${data['totalAmount']}", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildInfoBlock(String title, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.blueGrey),
            const SizedBox(width: 4),
            Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _buildActionRow(BuildContext context, String id) {
    return Row(
      children: [
        Expanded(child: _btn(context, id, "Shipped", Colors.black87)),
        const SizedBox(width: 12),
        Expanded(child: _btn(context, id, "Delivered", accentBlue)),
      ],
    );
  }

  Widget _btn(BuildContext context, String id, String status, Color color) {
    return TextButton(
      style: TextButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: () => _updateStatus(context, id, status),
      child: Text(status, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSuccessTag() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
      child: const Center(child: Text("Order Fulfilled ✅", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
    );
  }
}