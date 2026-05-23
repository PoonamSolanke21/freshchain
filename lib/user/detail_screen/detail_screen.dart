import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:freshchain/user/data/product_model.dart';
import 'package:freshchain/user/provider/cart_provider.dart';
import 'package:freshchain/user/provider/wishlist_provider.dart';
import 'package:freshchain/user/detail_screen/review_screen.dart';
import 'package:freshchain/user/basket_screen/basket_screen.dart';
import 'package:freshchain/user/basket_screen/checkout.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 1;
  late String selectedWeight;
  double basePrice = 0.0;
  double weightMultiplier = 1.0;

  @override
  void initState() {
    super.initState();
    basePrice = double.tryParse(widget.product.price.toString()) ?? 0.0;
    selectedWeight = widget.product.weight.contains("500g")
        ? "500g"
        : (widget.product.weight.isNotEmpty ? widget.product.weight[0] : "500g");
    _updateMultiplier(selectedWeight);
  }

  void _updateMultiplier(String weight) {
    String w = weight.toLowerCase().replaceAll(' ', '');
    setState(() {
      if (w == "500gm" || w == "500g") weightMultiplier = 1.0;
      else if (w == "1kg") weightMultiplier = 2.0;
      else if (w == "2kg") weightMultiplier = 4.0;
      else weightMultiplier = 1.0;
    });
  }

  double get currentTotalPrice => (basePrice * weightMultiplier) * quantity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const premiumGreen = Color(0xFF2E7D32);
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    final wishlist = Provider.of<WishlistProvider>(context);
    bool isFav = wishlist.isExist(widget.product);

    return Scaffold(
      backgroundColor: bgColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. TOP IMAGE SECTION
            Stack(
              children: [
                Container(
                  height: 380,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFF1F8E9),
                  ),
                  child: Hero(
                    tag: widget.product.image,
                    child: Image.network(
                      widget.product.image,
                      fit: BoxFit.cover, // ✅ Image covers full container
                      width: double.infinity,
                    ),
                  ),
                ),
                Positioned(
                  top: 45,
                  left: 20,
                  child: CircleAvatar(
                    backgroundColor: isDark ? Colors.black54 : Colors.white.withOpacity(0.9),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: textColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                Positioned(
                  top: 45,
                  right: 20,
                  child: CircleAvatar(
                    backgroundColor: isDark ? Colors.black54 : Colors.white.withOpacity(0.9),
                    child: IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : Colors.grey,
                      ),
                      onPressed: () => wishlist.toggleWishlist(widget.product),
                    ),
                  ),
                ),
              ],
            ),

            // 2. PRODUCT DETAILS
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.product.name,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textColor)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(5)),
                        child: Text("9.742 sold",
                            style: TextStyle(color: isDark ? Colors.white70 : Colors.grey.shade800,
                                fontWeight: FontWeight.bold, fontSize: 10)),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReviewScreen(productName: widget.product.name ))),
                        child: Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 20),
                            Text(" 4.8 (4.7k Reviews)",
                                style: TextStyle(
                                    color: isDark ? Colors.greenAccent : Colors.blue,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                    decoration: TextDecoration.underline
                                )),
                          ],
                        ),
                      )
                    ],
                  ),

                  // PRICE
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("₹${currentTotalPrice.toStringAsFixed(0)}.00",
                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black)),
                      const SizedBox(width: 10),
                      Text("₹${((basePrice * weightMultiplier) + 30) * quantity}",
                          style: const TextStyle(fontSize: 18, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                    ],
                  ),

                  const SizedBox(height: 25),
                  Text("Description", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 10),
                  Text(widget.product.description,
                      style: TextStyle(color: isDark ? Colors.grey : Colors.grey.shade600, fontSize: 15, height: 1.5)),

                  const SizedBox(height: 30),

                  // WEIGHT & QUANTITY
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Weight", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                  color: isDark ? Colors.white10 : Colors.white,
                                  border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade300),
                                  borderRadius: BorderRadius.circular(12)),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  dropdownColor: cardColor,
                                  isExpanded: true,
                                  value: selectedWeight,
                                  items: widget.product.weight.map((v) => DropdownMenuItem(
                                      value: v.toString(),
                                      child: Text(v.toString(), style: TextStyle(color: textColor)))).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() { selectedWeight = val; _updateMultiplier(val); });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Quantity", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                            const SizedBox(height: 10),
                            Container(
                              decoration: BoxDecoration(
                                  color: isDark ? Colors.white10 : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  IconButton(onPressed: () { if(quantity > 1) setState(() => quantity--); },
                                      icon: Icon(Icons.remove, color: textColor)),
                                  Text("$quantity", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                                  IconButton(onPressed: () => setState(() => quantity++),
                                      icon: Icon(Icons.add, color: textColor)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // 🟢 BUTTONS
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const Checkout()));
                          },
                          style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.grey, width: 2),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                          ),
                          child: const Text("Buy Now", style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            for (int i = 0; i < quantity; i++) {
                              context.read<CartProvider>().addToCart(widget.product, selectedWeight);
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text("Item added to cart!", style: TextStyle(color: Colors.white)),
                                  backgroundColor: Colors.grey.shade900, // ✅ Solid Dark Grey
                                  behavior: SnackBarBehavior.floating,
                                  action: SnackBarAction(
                                    label: "VIEW", // ✅ VIEW Button
                                    textColor: premiumGreen,
                                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BasketScreen())),
                                  ),
                                )
                            );
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: premiumGreen,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                          ),
                          child: const Text("Add to Cart", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}