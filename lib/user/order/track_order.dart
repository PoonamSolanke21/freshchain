import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:freshchain/user/provider/cart_provider.dart';

class Track_Order extends StatefulWidget {
  final CartItem? item;
  const Track_Order({super.key, this.item});

  @override
  State<Track_Order> createState() => _Track_OrderState();
}

class _Track_OrderState extends State<Track_Order> {
  final Color premiumGreen = const Color(0xFF2E7D32);

  String formatDate(DateTime date) => DateFormat("MMM dd").format(date);
  String formatTime(DateTime date) => DateFormat("hh:mm a").format(date);

  late List<Map<String, String>> statusList;

  @override
  void initState() {
    super.initState();
    statusList = [
      {
        "title": "Order In Transit",
        "date": formatDate(DateTime.now()),
        "time": "Tomorrow",
        "address": "Surat Main Hub, Gujarat",
        "isDone": "false"
      },
      {
        "title": "Order Shipped",
        "date": formatDate(DateTime.now()),
        "time": formatTime(DateTime.now().subtract(const Duration(minutes: 40))),
        "address": "FreshChain Warehouse, Sector 5",
        "isDone": "true"
      },
      {
        "title": "Order Packed",
        "date": formatDate(DateTime.now()),
        "time": formatTime(DateTime.now().subtract(const Duration(hours: 1))),
        "address": "Quality Check Center",
        "isDone": "true"
      },
      {
        "title": "Verified Payments",
        "date": formatDate(DateTime.now()),
        "time": formatTime(DateTime.now().subtract(const Duration(hours: 2))),
        "address": "Digital Payment Gateway",
        "isDone": "true"
      }
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    final displayItems = widget.item != null ? [widget.item!] : cart.orderHistory;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.grey.shade50,
      appBar: AppBar(
        centerTitle: true,
        title: Text("Track Order",
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: displayItems.isEmpty
          ? Center(child: Text("No active orders to track", style: TextStyle(color: textColor)))
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Ordered Items",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 12),

              ...displayItems.map((item) {
                double wNum = CartProvider.parseWeightToNum(item.selectedWeight);
                double total = (item.priceAtSelection * wNum) * item.quantity;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(item.product.image, width: 60, height: 60, fit: BoxFit.contain),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.product.name,
                                style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                            Text("${item.selectedWeight} | Qty: ${item.quantity}",
                                style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text("₹${total.toStringAsFixed(0)}",
                          style: TextStyle(fontWeight: FontWeight.bold, color: premiumGreen, fontSize: 16)),
                    ],
                  ),
                );
              }).toList(),

              const SizedBox(height: 20),

              // --- STATUS CARD ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [premiumGreen.withOpacity(0.8), premiumGreen]),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [BoxShadow(color: premiumGreen.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
                ),
                child: const Column(
                  children: [
                    Icon(Icons.local_shipping_rounded, size: 50, color: Colors.white),
                    SizedBox(height: 10),
                    Text("In Delivery", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text("Estimated Delivery: Tomorrow, 10:00 AM", style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),

              const SizedBox(height: 30),
              Text("Order Status",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 25),

              // --- CUSTOM STEPPER ---
              ListView.builder(
                itemCount: statusList.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, i) {
                  final statusItem = statusList[i];
                  bool isDone = statusItem['isDone'] == "true";
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDone ? premiumGreen : Colors.grey.shade300,
                                boxShadow: isDone ? [BoxShadow(color: premiumGreen.withOpacity(0.4), blurRadius: 5)] : []
                            ),
                            child: Icon(isDone ? Icons.check : Icons.circle, size: 14, color: Colors.white),
                          ),
                          if (i != statusList.length - 1)
                            Container(
                              width: 2,
                              height: 60,
                              decoration: BoxDecoration(
                                  color: isDone ? premiumGreen : Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(10)
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(statusItem['title']!,
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDone ? textColor : Colors.grey)),
                            Text("${statusItem['date']} | ${statusItem['time']}",
                                style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(statusItem['address']!,
                                style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 13)),
                            const SizedBox(height: 25),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    if (widget.item != null) {
                      context.read<CartProvider>().moveToCompleted(widget.item!);

                      ScaffoldMessenger.of(context).clearSnackBars();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text("Order Delivered Successfully!"),
                          backgroundColor: Colors.grey.shade900,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );

                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: premiumGreen,
                    elevation: 5,
                    shadowColor: premiumGreen.withOpacity(0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text("Confirm Delivery",
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}