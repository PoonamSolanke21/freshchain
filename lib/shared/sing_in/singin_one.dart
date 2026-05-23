import 'package:freshchain/shared/forget_password/forgetpassword_one.dart';
import 'package:freshchain/shared/sing_up/singup_one.dart';
import 'package:freshchain/user/main_page.dart';
import 'package:freshchain/admin/admin_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SingIn_One extends StatefulWidget {
  const SingIn_One({super.key});

  @override
  State<SingIn_One> createState() => _SingIn_OneState();
}

class _SingIn_OneState extends State<SingIn_One> {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  bool _isLoading = false;
  bool _isObscure = true;

  Future<void> _handleSignIn() async {
    String email = emailCtrl.text.trim();
    String password = passCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter both email and password")),
      );
      return;
    }

    setState(() { _isLoading = true; });

    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (email == "admin@gmail.com") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminDashboard()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainPage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = "Authentication Failed";

      if (e.code == 'user-not-found') {
        errorMessage = "No account found with this email.";
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        errorMessage = "Incorrect email or password. Please try again.";
      } else if (e.code == 'network-request-failed') {
        errorMessage = "Please check your internet connection.";
      } else if (e.code == 'user-disabled') {
        errorMessage = "This account has been disabled.";
      } else {
        errorMessage = e.message ?? "An unexpected error occurred.";
      }

      _showErrorDialog(errorMessage);
    } catch (e) {
      _showErrorDialog("Something went wrong. Please try again later.");
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Sign In Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          )
        ],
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 310,
              width: double.infinity,
              child: Image.asset(
                "assets/images/welcome.png",
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.green.shade50,
                  child: const Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.green),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Welcome back!",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textColor),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Sign in to access your fresh grocery account.",
                style: TextStyle(fontSize: 15, color: isDark ? Colors.white70 : Colors.black54),
              ),
            ),

            const SizedBox(height: 30),

            _buildInput(
              hint: "Email address",
              controller: emailCtrl,
              icon: Icons.email_outlined,
              isDark: isDark,
            ),

            const SizedBox(height: 15),

            _buildInput(
              hint: "Password",
              controller: passCtrl,
              icon: Icons.lock_outlined,
              isDark: isDark,
              isPass: true,
            ),

            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgetpasswordOne()));
                  },
                  child: const Text(
                      "Forgot password?",
                      style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSignIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 58),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Sign In', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),

            const SizedBox(height: 10),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                      "Don't have an account? ",
                      style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SingUp_One())),
                    child: const Text(
                        "Sign up",
                        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)
                    ),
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

  Widget _buildInput({
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required bool isDark,
    bool isPass = false
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300),
        ),
        child: TextField(
          controller: controller,
          obscureText: isPass ? _isObscure : false,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: InputDecoration(
            icon: Icon(icon, color: Colors.green),
            suffixIcon: isPass ? IconButton(
              icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
              onPressed: () => setState(() => _isObscure = !_isObscure),
            ) : null,
            border: InputBorder.none,
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
          ),
        ),
      ),
    );
  }
}