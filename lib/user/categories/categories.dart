import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:freshchain/user/data/product_model.dart';
import 'package:freshchain/user/detail_screen/detail_screen.dart';

class Categories extends StatefulWidget {
  final String selectedFilter;
  const Categories({super.key, required this.selectedFilter});

  @override
  State<Categories> createState() => _CategoriesState();
}

class _CategoriesState extends State<Categories> {
  // Constants for consistency
  final Color premiumGreen = const Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          "${widget.selectedFilter} Products",
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: bgColor,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: premiumGreen));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No products found", style: TextStyle(color: textColor)));
          }

          // Filter Logic
          var filteredDocs = snapshot.data!.docs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            String category = data['category'] ?? "";
            if (widget.selectedFilter == "All") return true;
            return category.toLowerCase() == widget.selectedFilter.toLowerCase();
          }).toList();

          if (filteredDocs.isEmpty) {
            return Center(child: Text("No products in this category", style: TextStyle(color: textColor)));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(15),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15
            ),
            itemCount: filteredDocs.length,
            itemBuilder: (context, index) {
              var data = filteredDocs[index].data() as Map<String, dynamic>;
              ProductModel product = ProductModel.fromMap(data);
              return _buildProductCard(product, cardColor, textColor, isDark);
            },
          );
        },
      ),
    );
  }

  Widget _buildProductCard(ProductModel product, Color cardColor, Color textColor, bool isDark) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (context) => ProductDetailScreen(product: product),
        ));
      },
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image Section
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Hero(
                  tag: product.image,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Image.network(product.image, fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
            // Product Name Section
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                product.name,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                "₹${product.price}",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: premiumGreen),
              ),
            ),
          ],
        ),
      ),
    );
  }
}