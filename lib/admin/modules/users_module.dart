import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class UsersModule extends StatelessWidget {
  const UsersModule({super.key});

  final Color primaryNavy = const Color(0xFF1A237E);
  final Color bgGray = const Color(0xFFF4F7FE);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGray,
      appBar: AppBar(
        title: const Text("Customer Directory",
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: primaryNavy,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          int totalUsers = snapshot.hasData ? snapshot.data!.docs.length : 0;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(35)),
                  ),
                  child: Column(
                    children: [
                      _statusHeader("Active Database", "$totalUsers Registered Users", Icons.people_alt_rounded),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 20)),

              SliverToBoxAdapter(child: _sectionTitle("User Profiles")),

              if (snapshot.connectionState == ConnectionState.waiting)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                SliverFillRemaining(child: _emptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        var doc = snapshot.data!.docs[index];
                        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

                        String name = data['name'] ?? "Guest User";
                        String email = data['email'] ?? "No Email";
                        String phone = data['phone'] ?? "No Phone";

                        String joinedOn = "Recently";
                        if (data['createdAt'] != null) {
                          DateTime dt = (data['createdAt'] as Timestamp).toDate();
                          joinedOn = DateFormat('dd MMM yyyy').format(dt);
                        }

                        return _userCard(name, email, phone, joinedOn);
                      },
                      childCount: snapshot.data!.docs.length,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
    );
  }

  Widget _statusHeader(String title, String subtitle, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: primaryNavy.withOpacity(0.05), shape: BoxShape.circle),
          child: Icon(icon, size: 40, color: primaryNavy),
        ),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500)),
        Text(subtitle, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryNavy)),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 25, bottom: 10),
      child: Text(title.toUpperCase(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1.2)),
    );
  }

  Widget _userCard(String name, String email, String phone, String date) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: primaryNavy.withOpacity(0.1),
          child: Text(name[0].toUpperCase(), style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold)),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(email, style: const TextStyle(fontSize: 13, color: Colors.grey)),
            Text("📞 $phone", style: TextStyle(fontSize: 12, color: primaryNavy.withOpacity(0.7), fontWeight: FontWeight.w500)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
            const SizedBox(height: 8),
            Text(date, style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.people_outline, size: 80, color: Colors.grey[300]),
        const SizedBox(height: 10),
        const Text("No Users Registered", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
      ],
    );
  }
}