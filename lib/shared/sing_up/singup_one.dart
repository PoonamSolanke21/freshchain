import 'package:freshchain/main.dart';
import 'package:freshchain/user/main_page.dart';
import 'package:freshchain/shared/sing_in/singin_one.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SingUp_One extends StatefulWidget {
  const SingUp_One({super.key});

  @override
  State<SingUp_One> createState() => _SingUp_OneState();
}

class _SingUp_OneState extends State<SingUp_One> {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();

  bool _isLoading = false;
  bool _isAgreed = true;

  Future<void> _handleSignUp() async {
    if (emailCtrl.text.isEmpty || passCtrl.text.isEmpty || nameCtrl.text.isEmpty) {
      _showSnackBar("Please fill Name, Email and Password");
      return;
    }

    if (!_isAgreed) {
      _showSnackBar("Please agree to the terms and conditions");
      return;
    }

    setState(() { _isLoading = true; });

    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passCtrl.text.trim(),
      );

      User? user = userCredential.user;

      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': nameCtrl.text.trim(),
          'email': emailCtrl.text.trim(),
          'phone': phoneCtrl.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
          'role': 'customer',
        });
      }

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const AuthWrapper()),
              (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      _showErrorDialog(e.message ?? "Registration Failed");
    } catch (e) {
      _showErrorDialog("Something went wrong. Please try again.");
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Colors.green)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 250,
              width: double.infinity,
              child: Image.asset(
                "assets/images/sing_up_one.png",
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.green.shade50,
                    child: const Icon(Icons.person_add, size: 50, color: Colors.green)
                ),
              ),
            ),

            const SizedBox(height: 15),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: const Text("Register Here", style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 20),

            buildInputField(context, controller: nameCtrl, hint: "Your Full Name", icon: Icons.person_outline),
            const SizedBox(height: 15),
            buildInputField(context, controller: emailCtrl, hint: "Email address", icon: Icons.email_outlined),
            const SizedBox(height: 15),
            buildInputField(context, controller: phoneCtrl, hint: "Phone (Optional)", icon: Icons.phone_android_outlined),
            const SizedBox(height: 15),
            buildInputField(context, controller: passCtrl, hint: "Password", icon: Icons.lock_outlined, isObscure: true),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10),
              child: Row(
                children: [
                  Checkbox(
                    value: _isAgreed,
                    onChanged: (value) => setState(() => _isAgreed = value!),
                    activeColor: Colors.green,
                  ),
                  const Expanded(
                    child: Text("I agree with the Terms & conditions.", style: TextStyle(fontSize: 13)),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSignUp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Create Account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),

            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Already have an account? ", style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SingIn_One())),
                    child: const Text("Login", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget buildInputField(BuildContext context, {required TextEditingController controller, required String hint, required IconData icon, bool isObscure = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2C2C2C) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextField(
          controller: controller,
          obscureText: isObscure,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: InputDecoration(
            icon: Icon(icon, color: isDark ? Colors.white54 : Colors.grey),
            border: InputBorder.none,
            hintText: hint,
            hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
          ),
        ),
      ),
    );
  }
}