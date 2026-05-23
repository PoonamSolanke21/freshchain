import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freshchain/user/homescreen/most_popularscreen.dart';
import 'package:provider/provider.dart';
import 'package:freshchain/user/data/product_model.dart';
import 'package:freshchain/user/detail_screen/detail_screen.dart';
import 'package:freshchain/user/homescreen/wishlist.dart';
import 'package:freshchain/user/basket_screen/basket_screen.dart';
import 'package:freshchain/user/provider/cart_provider.dart';
import 'package:freshchain/user/provider/wishlist_provider.dart';
import 'package:freshchain/user/homescreen/search_screen.dart';

class HomeUI extends StatefulWidget {
  const HomeUI({super.key});

  @override
  State<HomeUI> createState() => _HomeUIState();
}

class _HomeUIState extends State<HomeUI> {
  late PageController _pageController;
  Timer? _bannerTimer;
  int _currentPage = 0;
  String selectedCategory = "All";
  List<ProductModel> allProductsForSearch = [];
  Map<String, String> selectedWeights = {};

  List<String> bannerList = [
    'assets/images/banner/sale_3.png',
    'assets/images/banner/sale_1.png',
    'assets/images/banner/sale_2.png',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _bannerTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) return;
      if (_pageController.hasClients) {
        _currentPage = (_currentPage + 1) % bannerList.length;
        _pageController.animateToPage(_currentPage,
            duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    const premiumGreen = Color(0xFF2E7D32);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text('FreshChain',
            style: TextStyle(color: premiumGreen, fontWeight: FontWeight.bold, fontSize: 24)),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WishList())),
            icon: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
          ),
          _buildCartBadge(), // Cart badge button added here for consistency
        ],
        bottom: isDark ? PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.white10, height: 1.0),
        ) : null,
      ),
      body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('products').snapshots(),
          builder: (context, snapshot) {
            // ✅ Fix 1: Loading handle
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32)));
            }

            // ✅ Fix 2: Error handle
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }

            // ✅ Fix 3: Data assigning
            if (snapshot.hasData) {
              allProductsForSearch = snapshot.data!.docs
                  .map((doc) => ProductModel.fromMap(doc.data() as Map<String, dynamic>))
                  .toList();
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchField(isDark),
                  _buildSectionHeader("Special Offers", textColor),
                  _buildBannerSlider(),
                  const SizedBox(height: 15),
                  _buildEightCategoriesGrid(isDark, textColor),
                  _buildSectionHeader("Most Popular", textColor),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    child: _buildFilterButtons(isDark, premiumGreen),
                  ),
                  _buildFirebaseProductGrid(cardColor, textColor, isDark, premiumGreen),
                  const SizedBox(height: 20),
                  _buildSaleBanner('assets/images/banner/sale_1.png'),
                  _buildSaleBanner('assets/images/banner/sale_2.png'),
                  _buildSectionHeader("Top Products", textColor),
                  _buildLastFourProductsGrid(isDark, textColor, premiumGreen),
                  const SizedBox(height: 30),
                ],
              ),
            );
          }
      ),
    );
  }

  // --- Design Widgets (No change in styling) ---

  Widget _buildSearchField(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SearchScreen(allProducts: allProductsForSearch))),
        child: AbsorbPointer(
          child: TextField(
            readOnly: true,
            decoration: InputDecoration(
              hintText: 'Search fresh groceries...',
              hintStyle: const TextStyle(color: Colors.grey),
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF2E7D32)),
              filled: true,
              fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.grey[100],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(ProductModel product, Color cardColor, Color textColor, bool isDark, Color premiumGreen) {
    String productId = product.id.isEmpty ? product.name : product.id;
    if (!selectedWeights.containsKey(productId)) {
      selectedWeights[productId] = product.weight.isNotEmpty ? product.weight[0] : "1kg";
    }

    return StatefulBuilder(
      builder: (context, setCardState) {
        double basePrice = double.tryParse(product.price.toString()) ?? 0.0;
        double displayPrice = basePrice;

        // Weight selection logic
        if (selectedWeights[productId] == "500g") displayPrice = basePrice / 2;
        else if (selectedWeights[productId] == "250g") displayPrice = basePrice / 4;
        else if (selectedWeights[productId] == "2kg") displayPrice = basePrice * 2;

        return Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
                      child: Container(
                        width: double.infinity, margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
                            borderRadius: BorderRadius.circular(15)),
                        child: Hero(
                          tag: product.image + productId,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: product.image.startsWith('http')
                                ? Image.network(product.image, fit: BoxFit.contain)
                                : const Icon(Icons.image),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10, right: 10,
                      child: Consumer<WishlistProvider>(builder: (context, wishlist, child) {
                        bool isFav = wishlist.isExist(product);
                        return GestureDetector(
                          onTap: () => wishlist.toggleWishlist(product),
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: isDark ? Colors.black45 : Colors.white,
                            child: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? Colors.red : Colors.grey, size: 18),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(product.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor), maxLines: 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    Text("₹${displayPrice.toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: premiumGreen)),
                    const SizedBox(width: 4),
                    if(product.oldprice > 0)
                      Text("₹${product.oldprice}",
                          style: const TextStyle(color: Colors.grey, fontSize: 10, decoration: TextDecoration.lineThrough)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                            color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
                            borderRadius: BorderRadius.circular(10)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            dropdownColor: cardColor,
                            isExpanded: true,
                            value: selectedWeights[productId],
                            items: product.weight.map((dynamic value) => DropdownMenuItem<String>(
                                value: value.toString(),
                                child: Text(value.toString(), style: TextStyle(fontSize: 11, color: textColor, fontWeight: FontWeight.bold))
                            )).toList(),
                            onChanged: (val) => setCardState(() => selectedWeights[productId] = val!),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        context.read<CartProvider>().addToCart(product, selectedWeights[productId]!);
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text("Item added to cart!", style: TextStyle(color: Colors.white)),
                              backgroundColor: Colors.grey.shade900,
                              behavior: SnackBarBehavior.floating,
                              action: SnackBarAction(
                                label: "VIEW",
                                textColor: premiumGreen,
                                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BasketScreen())),
                              ),
                            )
                        );
                      },
                      child: Container(
                        height: 38, width: 45,
                        decoration: BoxDecoration(color: premiumGreen, borderRadius: BorderRadius.circular(10)),
                        child: Center(
                          child: const Text('ADD',style: TextStyle( color: Colors.white, fontSize: 15)
                                                ),
                        ),
                    ),),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, Color textColor) => Padding(
      padding: const EdgeInsets.fromLTRB(15, 25, 15, 12),
      child: Text(title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: textColor)));

  Widget _buildEightCategoriesGrid(bool isDark, Color textColor) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').limit(8).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox(height: 90);
        var docs = snapshot.data!.docs;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4, mainAxisSpacing: 10, childAspectRatio: 0.85,
          ),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            ProductModel product = ProductModel.fromMap(docs[index].data() as Map<String, dynamic>);
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.green.withOpacity(0.1),
                    ),
                    padding: const EdgeInsets.all(5),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.transparent,
                      backgroundImage: NetworkImage(product.image),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(product.name, style: TextStyle(fontSize: 12, color: textColor, fontWeight: FontWeight.w500), maxLines: 1),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFirebaseProductGrid(Color cardColor, Color textColor, bool isDark, Color premiumGreen) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        var filteredDocs = snapshot.data!.docs.where((doc) {
          var data = doc.data() as Map<String, dynamic>;
          return (selectedCategory == "All" || data['category'] == selectedCategory);
        }).toList();

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 15),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 0.62, crossAxisSpacing: 15, mainAxisSpacing: 15),
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) => _buildProductCard(
              ProductModel.fromMap(filteredDocs[index].data() as Map<String, dynamic>),
              cardColor, textColor, isDark, premiumGreen),
        );
      },
    );
  }

  Widget _buildBannerSlider() {
    return SizedBox(
      height: 180,
      child: PageView.builder(
        controller: _pageController,
        itemCount: bannerList.length,
        itemBuilder: (_, i) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
          child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(bannerList[i], fit: BoxFit.cover)),
        ),
      ),
    );
  }

  Widget _buildSaleBanner(String imagePath) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MostPopularScreen())),
          child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(imagePath, fit: BoxFit.cover, height: 120, width: double.infinity))),
    );
  }

  Widget _buildFilterButtons(bool isDark, Color premiumGreen) {
    List<String> filters = ["All", "Fruit", "Vegetable"];
    return Row(children: filters.map((f) => GestureDetector(
        onTap: () => setState(() => selectedCategory = f),
        child: Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            decoration: BoxDecoration(
                color: selectedCategory == f ? premiumGreen : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: selectedCategory == f ? premiumGreen : Colors.grey.shade300)),
            child: Text(f, style: TextStyle(color: selectedCategory == f ? Colors.white : (isDark ? Colors.white70 : premiumGreen), fontWeight: FontWeight.bold, fontSize: 13))
        )
    )).toList());
  }

  Widget _buildCartBadge() {
    return Consumer<CartProvider>(
        builder: (context, cart, child) {
          return IconButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BasketScreen())),
              icon: Badge(
                label: Text(cart.items.length.toString()),
                isLabelVisible: cart.items.isNotEmpty,
                backgroundColor: Colors.redAccent,
                child: const Icon(Icons.shopping_basket_rounded, color: Color(0xFF2E7D32), size: 28),
              )
          );
        }
    );
  }

  Widget _buildLastFourProductsGrid(bool isDark, Color textColor, Color premiumGreen) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').limit(4).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        var docs = snapshot.data!.docs;
        return GridView.builder(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), padding: const EdgeInsets.symmetric(horizontal: 15),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 15, crossAxisSpacing: 15, childAspectRatio: 1.1),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            ProductModel product = ProductModel.fromMap(docs[index].data() as Map<String, dynamic>);
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
              child: Container(
                decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : premiumGreen.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: premiumGreen.withOpacity(0.1))
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Expanded(child: Padding(padding: const EdgeInsets.all(10.0), child: Image.network(product.image, fit: BoxFit.contain))),
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(product.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor))),
                ]),
              ),
            );
          },
        );
      },
    );
  }
}