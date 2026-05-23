import 'package:flutter/material.dart';

class ShippingAddressScreen extends StatefulWidget {
  final String selectedAddress;

  const ShippingAddressScreen({super.key, required this.selectedAddress});

  @override
  _ShippingAddressScreenState createState() => _ShippingAddressScreenState();
}

class _ShippingAddressScreenState extends State<ShippingAddressScreen> {
  // Address List
  List<Map<String, dynamic>> addresses = [
    {"title": "Home", "subtitle": "61480 Sunbrook Park, PC 5679", "isDefault": true, "icon": Icons.home_outlined},
    {"title": "Office", "subtitle": "6993 Meadow Valley Terra, PC 3637", "isDefault": false, "icon": Icons.business_outlined},
    {"title": "Apartment", "subtitle": "21833 Clyde Gallagher, PC 4662", "isDefault": false, "icon": Icons.apartment_outlined},
    {"title": "Parent's House", "subtitle": "5259 Blue Bill Park, PC 4627", "isDefault": false, "icon": Icons.people_outline},
  ];

  String? tempSelectedAddress;

  @override
  void initState() {
    super.initState();
    tempSelectedAddress = widget.selectedAddress;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // 🎨 DESIGN COLORS
    const premiumGreen = Color(0xFF2E7D32);
    final bgColor = isDark ? const Color(0xFF121212) : Colors.grey.shade50;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Shipping Address",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20)),
        centerTitle: true,
        // ✅ FIXED: Dark mode mein Pure Black, Light mode mein Premium Green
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
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // List of existing addresses
                ...addresses.map((address) => addressCard(address, cardColor, textColor, subtitleColor!, premiumGreen, isDark)),

                // Add New Address Button
                GestureDetector(
                  onTap: () {
                    // Yahan form khulega
                  },
                  child: Container(
                    margin: const EdgeInsets.only(top: 10),
                    height: 55,
                    decoration: BoxDecoration(
                      color: isDark ? premiumGreen.withOpacity(0.05) : premiumGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: premiumGreen.withOpacity(0.5), style: BorderStyle.solid),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_location_alt_outlined, color: premiumGreen, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "Add New Address",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: premiumGreen),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Action Button Section (Apply Selection)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.05), blurRadius: 10, offset: const Offset(0, -5)),
              ],
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: premiumGreen,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.pop(context, tempSelectedAddress);
              },
              child: const Text(
                "Apply Selection",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget addressCard(Map address, Color cardBg, Color txtColor, Color subColor, Color accentColor, bool isDark) {
    final isSelected = tempSelectedAddress == address["subtitle"];
    return GestureDetector(
      onTap: () => setState(() => tempSelectedAddress = address["subtitle"]),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentColor : (isDark ? Colors.white12 : Colors.grey.withOpacity(0.1)),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: accentColor.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? accentColor.withOpacity(0.1) : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.05)),
                shape: BoxShape.circle,
              ),
              child: Icon(address["icon"], color: isSelected ? accentColor : Colors.grey),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(address["title"], style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: txtColor)),
                      if (address["isDefault"]) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text("Default", style: TextStyle(fontSize: 10, color: accentColor, fontWeight: FontWeight.bold)),
                        ),
                      ]
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(address["subtitle"], style: TextStyle(color: subColor, fontSize: 13, height: 1.3)),
                ],
              ),
            ),
            Radio<String>(
              value: address["subtitle"],
              groupValue: tempSelectedAddress,
              activeColor: accentColor,
              onChanged: (value) => setState(() => tempSelectedAddress = value),
            ),
          ],
        ),
      ),
    );
  }
}