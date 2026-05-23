import 'package:flutter/material.dart';
import 'categories.dart';

class CategoryFilterScreen extends StatefulWidget {
  const CategoryFilterScreen({super.key});

  @override
  State<CategoryFilterScreen> createState() => _CategoryFilterScreenState();
}

class _CategoryFilterScreenState extends State<CategoryFilterScreen> {
  String selectedFilter = "All";
  final Color premiumGreen = const Color(0xFF2E7D32);


  void showPremiumToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
            const SizedBox(width: 10),
            Text(
              message,
              style: const TextStyle(
                color: Colors.white, // 👈 White Text
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF212121),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Select Category",
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.filter_list_rounded, size: 60, color: premiumGreen.withOpacity(0.3)),
            const SizedBox(height: 20),
            Text(
              "Choose what you want to see:",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 40),

            // --- FILTER BUTTONS ---
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildFilterBtn("All"),
                  const SizedBox(width: 10),
                  _buildFilterBtn("Fruit"),
                  const SizedBox(width: 10),
                  _buildFilterBtn("Vegetable"),
                ],
              ),
            ),

            const SizedBox(height: 80),


            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: premiumGreen,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 2,
              ),
              onPressed: () {

                showPremiumToast(context, "$selectedFilter Category Applied");

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Categories(selectedFilter: selectedFilter),
                  ),
                );
              },
              child: const Text(
                "Apply Filter",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBtn(String title) {
    bool isSelected = selectedFilter == title;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        setState(() => selectedFilter = title);

        showPremiumToast(context, "Selected: $title");
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? premiumGreen : (isDark ? Colors.white10 : Colors.white),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
              color: isSelected ? premiumGreen : (isDark ? Colors.white24 : Colors.grey.shade300),
              width: 1.5),
          boxShadow: isSelected
              ? [BoxShadow(color: premiumGreen.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]
              : [],
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : (isDark ? Colors.white70 : premiumGreen),
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}