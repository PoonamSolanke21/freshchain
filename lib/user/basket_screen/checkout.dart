import 'package:flutter/material.dart';
import 'package:freshchain/user/basket_screen/ShippingAddressScreen.dart';
import 'package:provider/provider.dart';
import 'package:freshchain/user/provider/cart_provider.dart';
import 'package:freshchain/user/basket_screen/payment_one.dart';

class Checkout extends StatefulWidget {
  const Checkout({super.key});

  @override
  State<Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<Checkout> {
  String selectedAddress = "61480 Sunbrook Park, PC 5679";
  final double shippingCost = 100.0;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 🎨 DESIGN COLORS
    const premiumGreen = Color(0xFF2E7D32);
    final bgColor = isDark ? const Color(0xFF121212) : Colors.grey.shade50;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final borderColor = isDark ? Colors.white10 : Colors.grey.shade200;

    double subtotal = cart.totalAmount;
    double totalPayable = subtotal + shippingCost;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
            "Checkout",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20)
        ),
        centerTitle: true,
        // ✅ FIXED: Dark mode mein Black (0xFF121212), Light mode mein Matte Green
        backgroundColor: isDark ? const Color(0xFF121212) : premiumGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        // Dark mode mein niche ek halki line taaki Title thoda alag dikhe
        bottom: isDark ? PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.white10, height: 1.0),
        ) : null,
      ),
      body: cart.items.isEmpty
          ? Center(child: Text("Your cart is empty!", style: TextStyle(color: textColor)))
          : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 1. Shipping Address Section
            sectionTitle("Shipping Address", textColor),
            addressTile(selectedAddress, cardColor, textColor, borderColor, premiumGreen),

            /// 2. Order Summary
            sectionTitle("Order Summary", textColor),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cart.items.length,
              itemBuilder: (context, index) {
                final item = cart.items[index];
                double wValue = CartProvider.parseWeightToNum(item.selectedWeight);
                double finalItemTotal = (item.priceAtSelection * wValue) * item.quantity;

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: borderColor),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    leading: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Image.network(item.product.image, height: 50, width: 50, fit: BoxFit.contain),
                    ),
                    title: Text(item.product.name, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                    subtitle: Text("${item.selectedWeight} × ${item.quantity}", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    trailing: Text("₹${finalItemTotal.toStringAsFixed(0)}",
                        style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 16)),
                  ),
                );
              },
            ),

            sectionTitle("Shipping Method", textColor),
            simpleTile(
              icon: Icons.local_shipping_outlined,
              text: "Choose Shipping Method",
              cardColor: cardColor,
              textColor: textColor,
              borderColor: borderColor,
              premiumGreen: premiumGreen,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>  Payment_One())),
            ),

            /// 3. Promo Code Section
            sectionTitle("Promo Code", textColor),
            promoCodeField(isDark, cardColor, textColor, borderColor, premiumGreen),

            /// 4. Final Bill Summary
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.05), blurRadius: 10)],
              ),
              child: Column(
                children: [
                  rowItem("Subtotal", "₹${subtotal.toStringAsFixed(0)}", textColor, premiumGreen),
                  rowItem("Shipping", "₹${shippingCost.toStringAsFixed(0)}", textColor, premiumGreen),
                  rowItem("Discount", "- ₹0", textColor, premiumGreen),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                  rowItem("Total Payable", "₹${totalPayable.toStringAsFixed(0)}", textColor, premiumGreen, isBold: true),
                ],
              ),
            ),

            /// 5. Place Order Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: premiumGreen,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) =>  Payment_One())),
                child: const Text("Place Order Now",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- UI HELPERS ---

  Widget sectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 25, 15, 12),
      child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
    );
  }

  Widget addressTile(String address, Color bg, Color text, Color border, Color green) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: bg, border: Border.all(color: border), borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Icon(Icons.location_on, color: green, size: 28),
          const SizedBox(width: 15),
          Expanded(child: Text(address, style: TextStyle(fontSize: 14, color: text, height: 1.4))),
          IconButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ShippingAddressScreen(selectedAddress: selectedAddress)),
                );
                if (result != null) setState(() => selectedAddress = result);
              },
              icon: const Icon(Icons.edit_note, color: Colors.grey, size: 26)),
        ],
      ),
    );
  }

  Widget promoCodeField(bool isDark, Color cardColor, Color textColor, Color border, Color green) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(color: cardColor, border: Border.all(color: border), borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              style: TextStyle(color: textColor),
              decoration: const InputDecoration(border: InputBorder.none, hintText: "Enter Promo Code", hintStyle: TextStyle(color: Colors.grey)),
            ),
          ),
          TextButton(onPressed: () {}, child: Text("APPLY", style: TextStyle(color: green, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget rowItem(String left, String right, Color textColor, Color green, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(left, style: TextStyle(fontSize: 16, color: isBold ? textColor : Colors.grey, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(right, style: TextStyle(fontSize: isBold ? 20 : 16, fontWeight: isBold ? FontWeight.bold : FontWeight.w600, color: isBold ? green : textColor)),
        ],
      ),
    );
  }

  Widget simpleTile({required IconData icon, required String text, required Color cardColor, required Color textColor, required Color borderColor, required Color premiumGreen, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: cardColor, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(15)),
        child: Row(
          children: [
            Icon(icon, color: premiumGreen),
            const SizedBox(width: 15),
            Expanded(child: Text(text, style: TextStyle(fontWeight: FontWeight.w600, color: textColor))),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }
}