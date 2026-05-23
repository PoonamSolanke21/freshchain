import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ✅ Added
import 'package:firebase_auth/firebase_auth.dart';    // ✅ Added
import 'package:freshchain/user/provider/cart_provider.dart';
import 'package:freshchain/user/main_page.dart';

class View_Order extends StatefulWidget {
  const View_Order({super.key});

  @override
  State<View_Order> createState() => _View_OrderState();
}

class _View_OrderState extends State<View_Order> {
  late String transactionID;
  late String currentOrderDate;
  bool _isUploading = false; // Loading state check karne ke liye

  @override
  void initState() {
    super.initState();
    transactionID = "TXN${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}";
    currentOrderDate = DateFormat('MMM dd, yyyy | hh:mm a').format(DateTime.now());
  }

  void navigateToOrders() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainPage(initialIndex: 3)),
          (route) => false,
    );
  }

  // ✅ New: Firestore mein order upload karne ka function
  Future<void> _uploadOrderToFirebase(CartProvider cart) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isUploading = true);

    try {
      // Loop: Taki har item Admin ko alag se dikhe
      for (var item in cart.items) {
        double wNum = CartProvider.parseWeightToNum(item.selectedWeight);
        double itemTotal = (item.priceAtSelection * wNum) * item.quantity;

        await FirebaseFirestore.instance.collection('orders').add({
          'orderId': transactionID,
          'userId': user.uid,
          'userName': user.displayName ?? "Customer",
          'userEmail': user.email,
          'productName': item.product.name,
          'productImage': item.product.image,
          'quantity': item.quantity,
          'selectedWeight': item.selectedWeight,
          'totalAmount': itemTotal,
          'status': 'Pending', // Initial Status
          'timestamp': FieldValue.serverTimestamp(),
          'orderDate': currentOrderDate,
        });
      }

      // Local Provider update
      cart.placeOrder();

      if (mounted) {
        navigateToOrders();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Order Success & Saved to Cloud!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Cloud Save Error: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    double subtotal = cart.totalAmount;
    double promoDiscount = 20.0;
    double finalTotal = (subtotal - promoDiscount).clamp(0, double.infinity);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        navigateToOrders();
      },
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.grey.shade50,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text("Order Details",
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: textColor),
            onPressed: navigateToOrders,
          ),
        ),
        body: cart.items.isEmpty
            ? const Center(child: Text("No items in cart"))
            : SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text("Purchased Items",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 15),

              ...cart.items.map((item) {
                double wNum = CartProvider.parseWeightToNum(item.selectedWeight);
                double amount = (item.priceAtSelection * wNum) * item.quantity;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(item.product.image,
                            height: 55, width: 55, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.product.name,
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                            Text("${item.selectedWeight} x ${item.quantity}",
                                style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                      ),
                      Text("₹${amount.toStringAsFixed(0)}",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                    ],
                  ),
                );
              }).toList(),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _infoRow("Subtotal", "₹${subtotal.toStringAsFixed(0)}", textColor),
                    const SizedBox(height: 12),
                    _infoRow("Promo Discount", "-₹${promoDiscount.toStringAsFixed(0)}", Colors.red),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                    _infoRow("Total Amount", "₹${finalTotal.toStringAsFixed(0)}", textColor, isBold: true),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _infoRow("Payment Method", "My E-Wallet", textColor),
                    const SizedBox(height: 15),
                    _infoRow("Order Date", currentOrderDate, textColor),
                    const SizedBox(height: 15),
                    _infoRow("Transaction ID", transactionID, textColor),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Status", style: TextStyle(color: Colors.grey, fontSize: 14)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5CB85C),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text("PAID",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // --- FINAL SUCCESS BUTTON ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF439447),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  onPressed: _isUploading ? null : () => _uploadOrderToFirebase(cart),
                  child: _isUploading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("ORDER SUCCESSFUL - PAID",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: TextButton(
                  onPressed: () {
                    cart.clearCart();
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const MainPage(initialIndex: 0)),
                            (route) => false
                    );
                  },
                  child: const Text(" Back to Home",
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, Color valColor, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(value, style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: valColor,
            fontSize: isBold ? 16 : 14
        )),
      ],
    );
  }
}