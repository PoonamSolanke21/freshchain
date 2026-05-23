import 'package:freshchain/shared/forget_password/forgetpassword_three.dart';
import 'package:freshchain/shared/sing_up/singup_one.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ForgetpasswordOne extends StatefulWidget {
  const ForgetpasswordOne({super.key});
  @override
  State<ForgetpasswordOne> createState() => _ForgetpasswordOneState();
}

class _ForgetpasswordOneState extends State<ForgetpasswordOne> {
  final TextEditingController emailCtrl = TextEditingController();
  bool _isLoading = false;

  Future<void> sendResetLink() async {
    String email = emailCtrl.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enter your email."))
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Reset link sent to your email!"),
              backgroundColor: Colors.green
          )
      );

      Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ForgetpasswordThree())
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: Email not found or invalid."))
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
        title: Text('Forget Password',
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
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
                    "assets/images/forgetpassword/forget_password_one.png",
                    height: 280,
                    fit: BoxFit.contain
                )
            ),

            const SizedBox(height: 20),

            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text("Password Recovery",
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: textColor))
            ),

            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text("Enter your email to recover your password.",
                    style: TextStyle(fontSize: 15, color: subTextColor))
            ),

            const SizedBox(height: 35),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                    color: inputBg,
                    borderRadius: BorderRadius.circular(12)
                ),
                child: TextField(
                  controller: emailCtrl,
                  style: TextStyle(color: textColor),
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    icon: Icon(Icons.email_outlined, color: subTextColor),
                    border: InputBorder.none,
                    hintText: "Email address",
                    hintStyle: TextStyle(color: subTextColor.withOpacity(0.7)),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 60),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton(
                onPressed: _isLoading ? null : sendResetLink,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Next',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}