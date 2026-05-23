import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:freshchain/user/provider/cart_provider.dart';
import 'package:freshchain/user/order/track_order.dart';
 import 'package:freshchain/user/order/reviewsheet.dart'; // Ensure this is created

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Color premiumGreen = const Color(0xFF2E7D32);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void openReviewSheet(BuildContext context, dynamic item) {

  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          'My Orders',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: premiumGreen,
          indicatorWeight: 3,
          labelColor: premiumGreen,
          unselectedLabelColor: Colors.grey,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          tabs: const [
            Tab(text: "Pending"),
            Tab(text: "Completed"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrderTab(isPending: true),
          _buildOrderTab(isPending: false),
        ],
      ),
    );
  }

  Widget _buildOrderTab({required bool isPending}) {
    final cart = context.watch<CartProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final orderItems = isPending ? cart.orderHistory : cart.completedOrders;

    if (orderItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey.withOpacity(0.3)),
            const SizedBox(height: 15),
            Text(
              isPending ? "No pending orders found" : "No completed orders yet",
              style: TextStyle(color: isDark ? Colors.white54 : Colors.grey, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: orderItems.length,
      itemBuilder: (context, index) {
        final item = orderItems[index];

        double wNum = CartProvider.parseWeightToNum(item.selectedWeight);
        double finalPrice = item.priceAtSelection * wNum * item.quantity;

        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              // Product Image
              Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.all(8),
                child: Image.network(
                  item.product.image,
                  width: 70, height: 70, fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                ),
              ),
              const SizedBox(width: 15),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${item.selectedWeight} • Qty: ${item.quantity}",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isPending ? Colors.orange.withOpacity(0.12) : premiumGreen.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        isPending ? "In Delivery" : "Delivered",
                        style: TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold,
                          color: isPending ? Colors.orange.shade800 : premiumGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Price and Action Button
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "₹${finalPrice.toStringAsFixed(0)}",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: premiumGreen),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(

        onPressed: () {
        if (isPending) {
        Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => Track_Order(item: item)),
        );
        } else {
        showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => ReviewBottomSheet(item: item),
        );
        }
        },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPending ? premiumGreen : Colors.blueAccent.withOpacity(0.1),
                      foregroundColor: isPending ? Colors.white : Colors.blueAccent,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(isPending ? "Track" : "Review",
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),

                ],
              ),
            ],
          ),
        );
      },
    );
  }
}