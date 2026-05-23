import 'package:flutter/material.dart';

class ReviewScreen extends StatefulWidget {
  final String productName;

  const ReviewScreen({super.key, required this.productName});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  String selectedFilter = "All";
  final Color premiumGreen = const Color(0xFF2E7D32);

  final List<Map<String, dynamic>> reviewData = [
    {"name": "Darlene Robertson", "comment": "The item is very good, my son likes it every day 💯", "profileImg": "assets/images/users_dp/img.png", "like": 729, "rating": 5, "time": "6 days ago"},
    {"name": "Jane Cooper", "comment": "Fast delivery! Arrived in just 1 day 👍", "profileImg": "assets/images/users_dp/img_1.png", "like": 625, "rating": 4, "time": "6 days ago"},
    {"name": "Jenny Wilson", "comment": "Highly recommended 😍", "profileImg": "assets/images/users_dp/img_2.png", "like": 578, "rating": 4, "time": "8 days ago"},
    {"name": "Marvin McKinney", "comment": "My son likes it very much 💯", "profileImg": "assets/images/users_dp/img_3.png", "like": 347, "rating": 4, "time": "6 weeks ago"},
    {"name": "Priya Sharma", "comment": "Bad experience, delivery was late.", "profileImg": "assets/images/users_dp/img.png", "like": 210, "rating": 2, "time": "6 days ago"},
    {"name": "Anjali Singh", "comment": "Average quality. 😍", "profileImg": "assets/images/users_dp/img_1.png", "like": 180, "rating": 3, "time": "5 days ago"},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    // --- FILTER LOGIC ---
    List<Map<String, dynamic>> filteredReviews = reviewData.where((review) {
      if (selectedFilter == "All") return true;
      return review['rating'].toString() == selectedFilter.split(" ")[0];
    }).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20),
            onPressed: () => Navigator.pop(context)
        ),
        title: Text(
            widget.productName,
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          _buildFilterChips(isDark),
          const Divider(height: 30, thickness: 0.5),
          Expanded(
            child: filteredReviews.isEmpty
                ? _buildEmptyState(isDark)
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: filteredReviews.length,
              itemBuilder: (context, index) => _buildReviewCard(filteredReviews[index], isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(bool isDark) {
    List<String> filters = ["All", "5 Star", "4 Star", "3 Star", "2 Star"];
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: filters.length,
        itemBuilder: (context, i) {
          bool isSelected = selectedFilter == filters[i];
          return GestureDetector(
            onTap: () => setState(() => selectedFilter = filters[i]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: isSelected ? premiumGreen : (isDark ? Colors.white10 : Colors.grey.shade100),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: isSelected ? premiumGreen : Colors.transparent),
              ),
              child: Center(
                child: Text(
                    filters[i],
                    style: TextStyle(
                        color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.grey.shade700),
                        fontWeight: FontWeight.bold,
                        fontSize: 14
                    )
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> review, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: premiumGreen.withOpacity(0.1),
                backgroundImage: AssetImage(review['profileImg']),
                onBackgroundImageError: (_, __) => const Icon(Icons.person),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review['name'],
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? Colors.white : Colors.black)),
                    Text(review['time'],
                        style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              // Rating Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: premiumGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                    Text(" ${review['rating']}",
                        style: TextStyle(fontWeight: FontWeight.bold, color: premiumGreen, fontSize: 13)),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          Text(
              review['comment'],
              style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black87,
                  fontSize: 14,
                  height: 1.5
              )
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.thumb_up_off_alt, size: 16, color: premiumGreen),
              const SizedBox(width: 5),
              Text("${review['like']}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.rate_review_outlined, size: 60, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 10),
          Text("No reviews found for this rating",
              style: TextStyle(color: isDark ? Colors.white54 : Colors.grey)),
        ],
      ),
    );
  }
}