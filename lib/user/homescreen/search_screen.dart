import 'package:flutter/material.dart';
import 'package:freshchain/user/data/product_model.dart';
import 'package:freshchain/user/detail_screen/detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final List<ProductModel> allProducts;

  const SearchScreen({super.key, required this.allProducts});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<ProductModel> searchResults = [];
  List<String> recentSearches = [];
  String query = "";

  void searchProduct(String value) {
    setState(() {
      query = value;

      if (value.isEmpty) {
        searchResults = [];
        return;
      }

      String lower = value.toLowerCase();

      searchResults = widget.allProducts
          .where((item) => item.name.toLowerCase().startsWith(lower))
          .toList();
    });
  }

  void addToRecent(String name) {
    if (!recentSearches.contains(name)) {
      setState(() {
        recentSearches.insert(0, name);
        if (recentSearches.length > 6) recentSearches.removeLast();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF8F8FF);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final subTextColor = isDark ? Colors.grey.shade400 : Colors.grey;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black),
        title: Container(
          height: 45,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2C2C2C) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
          ),
          child: TextField(
            onChanged: searchProduct,
            autofocus: true,
            style: TextStyle(color: textColor),
            onSubmitted: (value) {
              if (value.isNotEmpty) addToRecent(value);
            },
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: Colors.green),
              hintText: "Search vegetables...",
              hintStyle: TextStyle(color: subTextColor),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: query.isEmpty
            ? buildRecentSection(textColor, subTextColor, isDark)
            : buildSearchResults(cardColor, textColor, subTextColor),
      ),
    );
  }

  Widget buildRecentSection(Color textColor, Color subTextColor, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Recent Search",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
            if (recentSearches.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => recentSearches.clear()),
                child: const Text("Clear All",
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        recentSearches.isEmpty
            ? Center(child: Padding(padding: const EdgeInsets.only(top: 20), child: Text("No recent searches", style: TextStyle(color: subTextColor))))
            : Expanded(
          child: ListView.builder(
            itemCount: recentSearches.length,
            itemBuilder: (context, index) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.history, color: subTextColor),
                title: Text(recentSearches[index], style: TextStyle(color: textColor)),
                onTap: () => searchProduct(recentSearches[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildSearchResults(Color cardColor, Color textColor, Color subTextColor) {
    return searchResults.isEmpty
        ? Center(child: Text("No items found for \"$query\"", style: TextStyle(color: subTextColor, fontSize: 16)))
        : ListView.builder(
      padding: const EdgeInsets.only(top: 15),
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final item = searchResults[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))]),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            leading: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: Image.network(item.image, width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c, e, s) => const Icon(Icons.broken_image)),
            ),
            title: Text(item.name, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text("₹${item.price}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            onTap: () {
              addToRecent(item.name);
              Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailScreen(product: item)));
            },
          ),
        );
      },
    );
  }
}