import 'package:freshchain/shared/forget_password/forgetpassword_four.dart';
import 'package:flutter/material.dart';

class ForgetpasswordThree extends StatefulWidget {
  const ForgetpasswordThree({super.key});

  @override
  State<ForgetpasswordThree> createState() => _ForgetpasswordThreeState();
}

class _ForgetpasswordThreeState extends State<ForgetpasswordThree> {
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  bool _isObscure = true;
  bool _isLoading = false;

  void handlePasswordChange() async {
    String newPass = newPasswordController.text.trim();
    String confirmPass = confirmPasswordController.text.trim();

    if (newPass.isEmpty || confirmPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill both fields")),
      );
      return;
    }

    if (newPass != confirmPass) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const ForgetPassword_Four()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final subTextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final inputBg = isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Set New Password', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        backgroundColor: bgColor,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 7),
            Center(
              child: Image.asset(
                "assets/images/forgetpassword/forget_password_three.png",
                height: 280,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text("Set New Password", style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: textColor)),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text("Create a new password to secure your account.", style: TextStyle(fontSize: 16, color: subTextColor)),
            ),
            const SizedBox(height: 25),
            _buildPasswordField(newPasswordController, "New Password", inputBg, textColor, subTextColor),
            _buildPasswordField(confirmPasswordController, "Confirm Password", inputBg, textColor, subTextColor),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton(
                onPressed: _isLoading ? null : handlePasswordChange,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Change Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController controller, String hint, Color bg, Color txt, Color sub) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        height: 65,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
        child: TextField(
          controller: controller,
          obscureText: _isObscure,
          style: TextStyle(color: txt),
          decoration: InputDecoration(
            icon: Icon(Icons.lock_outline, color: sub),
            suffixIcon: IconButton(
              icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility, color: sub),
              onPressed: () => setState(() => _isObscure = !_isObscure),
            ),
            border: InputBorder.none,
            hintText: hint,
          ),
        ),
      ),
    );
  }
}