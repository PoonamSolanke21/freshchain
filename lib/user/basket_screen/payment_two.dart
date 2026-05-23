import 'package:freshchain/user/basket_screen/e_receipt.dart';
import 'package:freshchain/user/basket_screen/view_order.dart';
import 'package:flutter/material.dart';

class Payment_Two extends StatefulWidget {
  const Payment_Two({super.key});

  @override
  State<Payment_Two> createState() => _Payment_TwoState();
}

class _Payment_TwoState extends State<Payment_Two> {
  String paymenttype = "Razorpay";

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
    final borderColor = isDark ? Colors.white12 : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Online Payment',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20)),
        centerTitle: true,
        // ✅ FIXED: Dark Mode mein Black, Light Mode mein Matte Green
        backgroundColor: isDark ? const Color(0xFF121212) : premiumGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        // Dark mode line for separation
        bottom: isDark ? PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.white10, height: 1.0),
        ) : null,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select your preferred gateway to pay via UPI, Card or Net Banking.',
              style: TextStyle(color: subtitleColor, fontSize: 15, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 25),

            // Payment Options
            buildPaymentOption("Razorpay", 'assets/images/payment/img_11.png', premiumGreen, textColor, cardBg, borderColor, isDark),
            const SizedBox(height: 16),
            buildPaymentOption("PayU", 'assets/images/payment/img_12.png', premiumGreen, textColor, cardBg, borderColor, isDark, forceWhiteIcon: true),
            const SizedBox(height: 16),
            buildPaymentOption("Instamojo", 'assets/images/payment/img_13.png', premiumGreen, textColor, cardBg, borderColor, isDark),
            const SizedBox(height: 16),
            buildPaymentOption("PayPal", 'assets/images/payment/img.png', premiumGreen, textColor, cardBg, borderColor, isDark),

            const Spacer(),

            // Confirm Button
            SizedBox(
              height: 60,
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: premiumGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                onPressed: () => showSuccessDialog(context, premiumGreen, isDark),
                child: const Text(
                  'Confirm Payment',
                  style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget buildPaymentOption(String name, String asset, Color accentColor, Color textColor, Color cardBg, Color borderCol, bool isDark, {bool forceWhiteIcon = false}) {
    final isSelected = paymenttype == name;
    return GestureDetector(
      onTap: () => setState(() => paymenttype = name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentColor : borderCol,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: accentColor.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))]
              : [],
        ),
        child: Row(
          children: [
            Container(
              height: 48, width: 48,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: forceWhiteIcon ? Colors.white : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100),
                shape: BoxShape.circle,
              ),
              child: Image.asset(asset, fit: BoxFit.contain),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                name,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: textColor),
              ),
            ),
            Radio(
              value: name,
              groupValue: paymenttype,
              activeColor: accentColor,
              onChanged: (value) => setState(() => paymenttype = value!),
            )
          ],
        ),
      ),
    );
  }

  void showSuccessDialog(BuildContext context, Color premiumGreen, bool isDark) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 90, width: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: premiumGreen.withOpacity(0.1),
                  ),
                  child: Icon(Icons.check_circle_rounded, size: 70, color: premiumGreen),
                ),
                const SizedBox(height: 25),
                Text(
                  'Order Successful!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black),
                ),
                const SizedBox(height: 12),
                Text(
                  'Thank you for shopping with FreshChain! Your order is being processed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 14),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: premiumGreen,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const View_Order())),
                    child: const Text('View Order', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: premiumGreen, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const E_Receipt())),
                    child: const Text("Download E-Receipt", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}