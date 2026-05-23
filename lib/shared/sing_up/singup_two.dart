import 'package:cloud_firestore/cloud_firestore.dart'; // Firestore ke liye
import 'package:firebase_auth/firebase_auth.dart';
import 'package:freshchain/user/main_page.dart';
import 'package:freshchain/shared/sing_up/singup_three.dart';
import 'package:flutter/material.dart';

class Sing_Up_Two extends StatefulWidget {
  @override
  State<Sing_Up_Two> createState() => _Sing_Up_TwoState();
}

class _Sing_Up_TwoState extends State<Sing_Up_Two> {
  // 1. Controllers for data
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController dobCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  bool _isLoading = false;

  // 2. Save Data Function
  Future<void> _saveUserData() async {
    if (nameCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter your name")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;

      // Firestore mein data save ho raha hai
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'fullName': nameCtrl.text.trim(),
        'dob': dobCtrl.text.trim(),
        'phone': phoneCtrl.text.trim(),
        'createdAt': DateTime.now(),
      }, SetOptions(merge: true));

      Navigator.push(context, MaterialPageRoute(builder: (context) => Sing_Up_Three()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 70,
                    backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                    child: Icon(Icons.person_outline, size: 70, color: isDark ? Colors.white54 : Colors.grey),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.green,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        onPressed: () {
                          // Image picker logic yahan aayega
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text('Upload Image', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 30),

            // Input Fields
            buildField(nameCtrl, "Full Name", Icons.person),
            const SizedBox(height: 15),
            buildField(dobCtrl, "Date of birth", Icons.calendar_today, type: TextInputType.datetime),
            const SizedBox(height: 15),
            buildField(phoneCtrl, "Phone Number", Icons.phone, type: TextInputType.phone),

            const SizedBox(height: 50),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainPage())),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.green),
                      minimumSize: const Size(0, 55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Skip', style: TextStyle(color: Colors.green, fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveUserData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Continue', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildField(TextEditingController controller, String hint, IconData icon, {TextInputType type = TextInputType.text}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          icon: Icon(icon, color: Colors.green),
          border: InputBorder.none,
          hintText: hint,
        ),
      ),
    );
  }
}