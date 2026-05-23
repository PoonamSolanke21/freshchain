import 'package:flutter/material.dart';
import 'package:freshchain/user/data/product_model.dart';

class WishlistProvider with ChangeNotifier {
  // Yeh list saare favorite items ko store karegi
  final List<ProductModel> _wishlistItems = [];

  // Bahar se items ko access karne ke liye getter
  List<ProductModel> get items => _wishlistItems;

  // Add ya Remove karne ka main logic
  void toggleWishlist(ProductModel product) {
    // Check karo ki kya product pehle se list mein hai?
    final isExist = _wishlistItems.any((item) => item.name == product.name);

    if (isExist) {
      // Agar pehle se hai, toh usey hata do (Unselect)
      _wishlistItems.removeWhere((item) => item.name == product.name);
    } else {
      // Agar nahi hai, toh usey add karo (Select)
      _wishlistItems.add(product);
    }

    // Yeh line sabse important hai!
    // Isse hi Home screen aur Wishlist screen ko pata chalta hai ki UI update karni hai.
    notifyListeners();
  }

  // Heart icon ka color decide karne ke liye function
  bool isExist(ProductModel product) {
    return _wishlistItems.any((item) => item.name == product.name);
  }
}