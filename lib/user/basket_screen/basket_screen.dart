import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:freshchain/user/provider/cart_provider.dart';
import 'package:freshchain/user/basket_screen/checkout.dart';

class BasketScreen extends StatelessWidget {
  const BasketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var cart = context.watch<CartProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const premiumGreen = Color(0xFF2E7D32); // Solid Forest Green
    final textColor = isDark ? Colors.white : Colors.black;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("My Cart", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: cart.items.isEmpty
          ? Center(
          child: Text("Your cart is empty!",
              style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 16)))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              itemCount: cart.items.length,
              itemBuilder: (context, index) {
                var item = cart.items[index];
                double wNum = CartProvider.parseWeightToNum(item.selectedWeight);
                double finalPrice = (item.priceAtSelection * wNum) * item.quantity;

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.3 : 0.03),
                          blurRadius: 10)
                    ],
                  ),
                  child: Row(
                    children: [
                      // Product Image
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                            color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
                            borderRadius: BorderRadius.circular(12)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(item.product.image, fit: BoxFit.contain),
                        ),
                      ),
                      const SizedBox(width: 15),
                      // Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(item.product.name,
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                                GestureDetector(
                                  onTap: () => cart.removeItem(item.product, item.selectedWeight),
                                  child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                                ),
                              ],
                            ),
                            Text("Weight: ${item.selectedWeight}",
                                style: const TextStyle(color: Colors.grey, fontSize: 13)),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("₹${finalPrice.toStringAsFixed(0)}",
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isDark ? Colors.white70 : Colors.black87)),

                                // Quantity Controls
                                Container(
                                  decoration: BoxDecoration(
                                      color: isDark ? Colors.black26 : Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Row(
                                    children: [
                                      _qtyBtn(Icons.remove, () => cart.updateQuantity(index, false), textColor),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                        child: Text("${item.quantity}",
                                            style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                                      ),
                                      _qtyBtn(Icons.add, () => cart.updateQuantity(index, true), textColor),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          _buildBottomSection(context, cart, isDark, textColor, premiumGreen),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap, Color iconColor) {
    return GestureDetector(
        onTap: onTap,
        child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(icon, size: 18, color: iconColor)));
  }

  Widget _buildBottomSection(BuildContext context, CartProvider cart, bool isDark, Color textColor, Color premiumGreen) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Amount",
                  style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500)),
              Text("₹${cart.totalAmount.toStringAsFixed(0)}",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const Checkout())),
            style: ElevatedButton.styleFrom(
                backgroundColor: premiumGreen, // ✅ Matte Green Button
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0),
            child: const Text("Go to Checkout",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 10), // Padding for bottom
        ],
      ),
    );
  }
}