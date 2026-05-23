import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:freshchain/user/profile/edit_profile.dart';
import 'package:freshchain/user/data/user_data.dart';
import 'package:freshchain/user/homescreen/most_popularscreen.dart';
import 'package:freshchain/user/homescreen/wishlist.dart';
import 'package:freshchain/user/order/order_screen.dart';
import 'package:freshchain/user/profile/privacy_policy.dart';
import 'package:freshchain/login_screen.dart';
import 'package:freshchain/user/data/theme_notifier.dart';
import 'package:provider/provider.dart';
import 'package:freshchain/shared/boarding/onboarding_four.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Color premiumGreen = const Color(0xFF2E7D32);

  void _goToEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Edit_Profile()),
    );
    if (result == true) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.grey.shade50;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : premiumGreen,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'My Profile',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Header Background
            Stack(
              children: [
                Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : premiumGreen,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Center(
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: CircleAvatar(
                            radius: 60,
                            backgroundImage: AssetImage(UserData.profileImage),
                          ),
                        ),
                        Positioned(
                          bottom: 5,
                          right: 5,
                          child: GestureDetector(
                            onTap: _goToEditProfile,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.orange,
                              child: const Icon(Icons.edit_rounded, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),
            Text(
              UserData.fullName,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: textColor),
            ),
            Text(
              UserData.email,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),

            const SizedBox(height: 30),

            // Profile Menu Section
            _buildMenuSection([
              _profileMenuTile(
                icon: Icons.person_outline_rounded,
                title: 'Edit Profile',
                onTap: _goToEditProfile,
                textColor: textColor,
              ),
              _profileMenuTile(
                icon: Icons.shopping_bag_outlined,
                title: 'My Orders',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderScreen())),
                textColor: textColor,
              ),
              _profileMenuTile(
                icon: Icons.favorite_border_rounded,
                title: 'Wishlist',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WishList())),
                textColor: textColor,
              ),
            ], isDark),

            const SizedBox(height: 20),

            _buildMenuSection([
              _profileMenuTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Privacy_Policy())),
                textColor: textColor,
              ),
              SwitchListTile(
                secondary: Icon(
                  context.watch<ThemeProvider>().isDark ? Icons.dark_mode : Icons.light_mode,
                  color: premiumGreen,
                ),
                title: Text("Dark Mode", style: TextStyle(color: textColor, fontWeight: FontWeight.w500)),
                value: context.watch<ThemeProvider>().isDark,
                onChanged: (value) => context.read<ThemeProvider>().toggleTheme(),
              ),
            ], isDark),

            const SizedBox(height: 30),

            // Logout Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: TextButton.icon(
                onPressed: () => _showLogoutDialog(context),
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
                label: const Text("Logout", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                style: TextButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.red.withOpacity(0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(List<Widget> children, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: Column(children: children),
    );
  }

  Widget _profileMenuTile({required IconData icon, required String title, required VoidCallback onTap, required Color textColor}) {
    return ListTile(
      leading: Icon(icon, color: premiumGreen),
      title: Text(title, style: TextStyle(fontSize: 15, color: textColor, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Logout"),
        content: const Text("Are you sure you want to exit?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) =>  OnBoardingFour()),
                      (route) => false,
                );
              }
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}