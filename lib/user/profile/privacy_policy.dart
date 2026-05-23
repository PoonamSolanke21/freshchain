import 'package:flutter/material.dart';

class Privacy_Policy extends StatelessWidget {
  const Privacy_Policy({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final subTextColor = isDark ? Colors.white70 : Colors.black87;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color premiumGreen = const Color(0xFF2E7D32);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          'Privacy Policy',
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        centerTitle: true,
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ek subtle illustration ya icon design ke liye
              Center(
                child: Icon(
                  Icons.verified_user_rounded,
                  size: 80,
                  color: premiumGreen.withOpacity(0.2),
                ),
              ),
              const SizedBox(height: 30),

              _buildSectionTitle('1. Types of Data We Collect', premiumGreen),
              _buildSectionBody(
                'We collect your name, email address, phone number, and delivery address to provide you with a seamless grocery delivery experience. We also collect device information to improve app performance.',
                subTextColor,
              ),

              const SizedBox(height: 30),
              _buildSectionTitle('2. Use of Your Personal Data', premiumGreen),
              _buildSectionBody(
                'Your data is used to process orders, manage your account, and provide customer support. We may also use your contact details to send updates about your order status and promotional offers.',
                subTextColor,
              ),

              const SizedBox(height: 30),
              _buildSectionTitle('3. Disclosure of Data', premiumGreen),
              _buildSectionBody(
                'FreshChain does not sell your personal data. We only share information with third-party partners (like delivery personnel) who are necessary to complete your order.',
                subTextColor,
              ),

              const SizedBox(height: 30),
              _buildSectionTitle('4. Security of Data', premiumGreen),
              _buildSectionBody(
                'The security of your data is important to us. We use industry-standard encryption methods to protect your personal information during transmission and storage.',
                subTextColor,
              ),

              const SizedBox(height: 50),
              Divider(color: Colors.grey.withOpacity(0.3)),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'Last Updated: January 2026',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 18,
        color: color,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildSectionBody(String body, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: Text(
        body,
        textAlign: TextAlign.left, // Left alignment reading ke liye best hai
        style: TextStyle(
          fontSize: 14,
          color: color,
          height: 1.6, // Line height for better readability
        ),
      ),
    );
  }
}