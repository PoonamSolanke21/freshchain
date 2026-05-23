import 'package:flutter/material.dart';
import 'package:freshchain/user/data/user_data.dart';

class Edit_Profile extends StatefulWidget {
  const Edit_Profile({super.key});

  @override
  State<Edit_Profile> createState() => _Edit_ProfileState();
}

class _Edit_ProfileState extends State<Edit_Profile> {
  late TextEditingController nameController;
  late TextEditingController lastnameController;
  late TextEditingController dobController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  final Color premiumGreen = const Color(0xFF2E7D32);

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: UserData.firstName);
    lastnameController = TextEditingController(text: UserData.lastName);
    dobController = TextEditingController(text: "21/07/2006");
    emailController = TextEditingController(text: UserData.email);
    phoneController = TextEditingController(text: UserData.phone);
  }

  @override
  void dispose() {
    nameController.dispose();
    lastnameController.dispose();
    dobController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // ✅ Fixed Toast Message (White Text on Dark Grey)
  void showSuccessToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
            const SizedBox(width: 10),
            Text(
              message,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF212121),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(15),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.grey.shade50,
      appBar: AppBar(
        title: Text("Edit Profile",
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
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
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              /// --- PROFILE IMAGE SECTION ---
              Center(
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: premiumGreen.withOpacity(0.2), width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: premiumGreen.withOpacity(0.1),
                        backgroundImage: AssetImage(UserData.profileImage),
                      ),
                    ),
                    Positioned(
                      bottom: 5,
                      right: 5,
                      child: GestureDetector(
                        onTap: () {
                          // Yahan image picker call hoga
                        },
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: premiumGreen,
                          child: const Icon(Icons.camera_alt_rounded, size: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              /// --- TEXTFIELDS ---
              _buildField("First Name", nameController, Icons.person_outline),
              const SizedBox(height: 20),
              _buildField("Last Name", lastnameController, Icons.person_outline),
              const SizedBox(height: 20),
              _buildField("Date of Birth", dobController, Icons.cake_outlined),
              const SizedBox(height: 20),
              _buildField("Email Address", emailController, Icons.email_outlined),
              const SizedBox(height: 20),
              _buildField("Phone Number", phoneController, Icons.phone_android_rounded),

              const SizedBox(height: 50),

              /// --- SAVE BUTTON ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    UserData.firstName = nameController.text.trim();
                    UserData.lastName = lastnameController.text.trim();
                    UserData.email = emailController.text.trim();
                    UserData.phone = phoneController.text.trim();

                    showSuccessToast(context, "Profile updated successfully!");

                    Future.delayed(const Duration(milliseconds: 500), () {
                      Navigator.pop(context, true);
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: premiumGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 4,
                    shadowColor: premiumGreen.withOpacity(0.4),
                  ),
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("  $label",
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: TextField(
            controller: controller,
            style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 15),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: premiumGreen, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            ),
          ),
        ),
      ],
    );
  }
}