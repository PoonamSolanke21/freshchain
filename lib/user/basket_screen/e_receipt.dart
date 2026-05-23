import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:freshchain/user/provider/cart_provider.dart';
import 'package:freshchain/user/main_page.dart';

class E_Receipt extends StatefulWidget {
  const E_Receipt({Key? key}) : super(key: key);

  @override
  State<E_Receipt> createState() => _E_ReceiptState();
}

class _E_ReceiptState extends State<E_Receipt> {
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    // 🎨 DESIGN SYSTEM
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const premiumGreen = Color(0xFF2E7D32);
    final bgColor = isDark ? const Color(0xFF121212) : Colors.grey.shade100;
    final paperColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    final now = DateTime.now();
    final dateStr = "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("E-Receipt",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20)),
        centerTitle: true,
        // ✅ DARK MODE: Pure Black, LIGHT MODE: Matte Green
        backgroundColor: isDark ? const Color(0xFF121212) : premiumGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: isDark ? PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.white10, height: 1.0),
        ) : null,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // 🔹 Receipt Paper Card
              Container(
                decoration: BoxDecoration(
                  color: paperColor,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 10)
                    )
                  ],
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    // Success Icon with glow
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: premiumGreen.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle_rounded, color: premiumGreen, size: 60),
                    ),
                    const SizedBox(height: 15),
                    Text("Payment Success!",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 5),
                    Text("FreshChain Order Confirmed",
                        style: TextStyle(color: isDark ? Colors.grey : Colors.grey.shade600, fontSize: 14)),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25, vertical: 25),
                      child: Divider(thickness: 1),
                    ),

                    // 🔹 Metadata Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: Column(
                        children: [
                          _buildReceiptRow("Receipt No", "#FC-${now.millisecondsSinceEpoch.toString().substring(8)}", textColor),
                          _buildReceiptRow("Date", dateStr, textColor),
                          _buildReceiptRow("Payment Mode", "Online", textColor),
                        ],
                      ),
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                      child: Divider(thickness: 1),
                    ),

                    // 🔹 Table Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(flex: 3, child: Text("Item", style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 15))),
                          Expanded(flex: 1, child: Text("Qty", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 15))),
                          Expanded(flex: 2, child: Text("Total", textAlign: TextAlign.end, style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 15))),
                        ],
                      ),
                    ),

                    // 🔹 Items List
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: cart.items.length,
                      itemBuilder: (context, index) {
                        final item = cart.items[index];
                        double wValue = CartProvider.parseWeightToNum(item.selectedWeight);
                        double amount = (item.priceAtSelection * wValue) * item.quantity;

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                          child: Row(
                            children: [
                              Expanded(flex: 3, child: Text(item.product.name, style: TextStyle(color: textColor, fontSize: 14))),
                              Expanded(flex: 1, child: Text("${item.quantity}", textAlign: TextAlign.center, style: TextStyle(color: textColor, fontSize: 14))),
                              Expanded(flex: 2, child: Text("₹${amount.toStringAsFixed(0)}", textAlign: TextAlign.end, style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 14))),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 30),
                    _buildDashedLine(isDark),

                    // 🔹 Grand Total
                    Padding(
                      padding: const EdgeInsets.all(25.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Grand Total", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                          Text("₹ ${cart.totalAmount.toStringAsFixed(0)}",
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: premiumGreen)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // 🔹 Action Buttons
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Receipt saved to gallery")),
                  );
                },
                icon: const Icon(Icons.file_download_outlined, color: Colors.white),
                label: const Text("Download E-Receipt",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: premiumGreen,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
              ),

              const SizedBox(height: 15),

              TextButton(
                onPressed: () {
                  cart.clearCart(); // Cart clear karna zaroori hai order ke baad
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const MainPage()),
                        (route) => false,
                  );
                },
                child: const Text("Back to Home",
                    style: TextStyle(color: premiumGreen, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildDashedLine(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(
          30,
              (index) => Expanded(
            child: Container(
              color: index % 2 == 0 ? Colors.transparent : (isDark ? Colors.white12 : Colors.grey.shade300),
              height: 2,
            ),
          ),
        ),
      ),
    );
  }
}