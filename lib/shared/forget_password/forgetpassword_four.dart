import 'package:freshchain/shared/sing_in/singin_one.dart';
import 'package:flutter/material.dart';

class ForgetPassword_Four extends StatelessWidget {
  const ForgetPassword_Four({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Center(child: Icon(Icons.check_circle, size: 100, color: Colors.green)),
          const SizedBox(height: 20),
          Text("Password Changed!", style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: textColor)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Text("Your password has been updated. You can now login with your new credentials.",
                textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey)),
          ),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context, MaterialPageRoute(builder: (context) => const SingIn_One()), (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Back to Login", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}