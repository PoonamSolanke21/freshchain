import 'package:freshchain/user/basket_screen/payment_two.dart';
import 'package:freshchain/user/basket_screen/view_order.dart';
import 'package:flutter/material.dart';

class Payment_One extends StatefulWidget {
  @override
  State<Payment_One> createState() => _Payment_OneState();
}

class _Payment_OneState extends State<Payment_One> {
  String selectedmethod = "online";

  // --- COD Success Dialog Logic ---
  void showSuccessDialog(BuildContext context, Color premiumGreen, bool isDark) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success Icon
                Container(
                  height: 90, width: 90,
                  decoration: BoxDecoration(color: premiumGreen.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(Icons.check_circle_rounded, color: premiumGreen, size: 70),
                ),
                const SizedBox(height: 25),
                Text("Order Successful!",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                const SizedBox(height: 12),
                Text("Your veggies are on the way. You can pay at the time of delivery.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 14)),
                const SizedBox(height: 30),
                // View Order Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: premiumGreen,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: () {
                      Navigator.pop(context); // Dialog close
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => View_Order()));
                    },
                    child: const Text("View Order Detail",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // 🎨 SOLID COLORS
    const premiumGreen = Color(0xFF2E7D32);
    final bgColor = isDark ? const Color(0xFF121212) : Colors.grey.shade50;
    final cardBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Payment Methods",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20)),
        centerTitle: true,
        backgroundColor: isDark ? const Color(0xFF121212) : premiumGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        // Dark mode separation line
        bottom: isDark ? PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.white10, height: 1.0),
        ) : null,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Select the payment method you want to use.',
                    style: TextStyle(color: subtitleColor, fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 25),

                  _buildPaymentCard(
                    id: "online",
                    title: "Online Payment",
                    icon: Icons.account_balance_wallet_outlined,
                    subtitle: "Pay via UPI, Card or Net Banking",
                    color: premiumGreen,
                    cardBg: cardBg,
                    textColor: textColor,
                    subColor: subtitleColor!,
                    isDark: isDark,
                  ),

                  const SizedBox(height: 16),

                  _buildPaymentCard(
                    id: "cod",
                    title: "Cash on Delivery",
                    icon: Icons.local_shipping_outlined,
                    subtitle: "Pay when you receive your veggies",
                    color: premiumGreen,
                    cardBg: cardBg,
                    textColor: textColor,
                    subColor: subtitleColor,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ),

          // Bottom Button Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                    blurRadius: 10, offset: const Offset(0, -5))
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: premiumGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                onPressed: () {
                  if (selectedmethod == "online") {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => Payment_Two()));
                  } else {
                    showSuccessDialog(context, premiumGreen, isDark);
                  }
                },
                child: Text(
                  selectedmethod == "online" ? "Continue to Pay" : "Place Order (COD)",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color cardBg,
    required Color textColor,
    required Color subColor,
    required bool isDark,
  }) {
    bool isSelected = selectedmethod == id;
    return GestureDetector(
      onTap: () => setState(() => selectedmethod = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : (isDark ? Colors.white12 : Colors.grey.withOpacity(0.2)),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: color.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 5))]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? color.withOpacity(0.1) : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.05)),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: isSelected ? color : Colors.grey, size: 28),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: subColor)),
                ],
              ),
            ),
            Radio(
              value: id,
              groupValue: selectedmethod,
              activeColor: color,
              onChanged: (value) => setState(() => selectedmethod = value!),
            ),
          ],
        ),
      ),
    );
  }
}