import 'package:flutter/material.dart';
import 'package:freshchain/user/data/product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;
  String selectedWeight;
  double priceAtSelection;

  CartItem({
    required this.product,
    this.quantity = 1,
    required this.selectedWeight,
    required this.priceAtSelection
  });
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];
  List<CartItem> get items => _items;

  // --- 1. Order History (Pending) ---
  final List<CartItem> _orderHistory = [];
  List<CartItem> get orderHistory => _orderHistory;

  // --- 2. Completed Orders List ---
  final List<CartItem> _completedOrders = [];
  List<CartItem> get completedOrders => _completedOrders;

  static double parseWeightToNum(String w) {
    String weight = w.toLowerCase().replaceAll(' ', '');
    if (weight.contains("500g") || weight.contains("500gm")) return 0.5;
    if (weight.contains("250g") || weight.contains("250gm")) return 0.25;
    if (weight.contains("2kg")) return 2.0;
    if (weight.contains("1kg")) return 1.0;
    return double.tryParse(weight.replaceAll("kg", "").replaceAll("g", "")) ?? 1.0;
  }

  // Order Place karne par Cart se Pending mein jayega
  void placeOrder() {
    if (_items.isNotEmpty) {
      _orderHistory.addAll(List.from(_items));
      _items.clear();
      notifyListeners();
    }
  }

  // --- 3. Naya Function: Pending se Completed mein move karne ke liye ---
  void moveToCompleted(CartItem item) {
    // Pending list se hatao
    _orderHistory.removeWhere((element) => element.product.name == item.product.name);
    // Completed list mein add karo
    _completedOrders.add(item);
    notifyListeners();
  }

  void addToCart(ProductModel product, String weight) {
    double newWeightValue = parseWeightToNum(weight);
    double basePrice = double.tryParse(product.price.toString()) ?? 0.0;

    int index = _items.indexWhere((item) => item.product.name == product.name);

    if (index >= 0) {
      double oldWeightValue = parseWeightToNum(_items[index].selectedWeight);
      double totalWeight = oldWeightValue + newWeightValue;

      _items[index].selectedWeight = totalWeight >= 1.0
          ? "${totalWeight.toStringAsFixed(1)} kg"
          : "${(totalWeight * 1000).toInt()} g";

      _items[index].priceAtSelection = basePrice;
    } else {
      _items.add(CartItem(
        product: product,
        selectedWeight: weight,
        priceAtSelection: basePrice,
        quantity: 1,
      ));
    }
    notifyListeners();
  }

  double get totalAmount {
    double total = 0.0;
    for (var item in _items) {
      double wValue = parseWeightToNum(item.selectedWeight);
      total += (item.priceAtSelection * wValue) * item.quantity;
    }
    return total;
  }

  void updateQuantity(int index, bool isAdd) {
    if (isAdd) {
      _items[index].quantity++;
    } else {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
    }
    notifyListeners();
  }

  void removeItem(ProductModel product, String weight) {
    _items.removeWhere((item) => item.product.name == product.name);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}