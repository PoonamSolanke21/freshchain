import 'package:flutter/material.dart';
import 'package:freshchain/user/categories/CategoryFilterScreen.dart';
import 'package:freshchain/user/home_ui.dart';
import 'package:freshchain/user/basket_screen/basket_screen.dart';
import 'package:freshchain/user/order/order_screen.dart';
import 'package:freshchain/user/profile/profile.dart';

class MainPage extends StatefulWidget {
  // initialIndex variable jo View_Order se data lega
  final int initialIndex;

  // Constructor: Default value 0 hai (Home)
  const MainPage({super.key, this.initialIndex = 0});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // late use kiya hai taaki initState mein value set ho sake
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    // Jo index pass kiya jayega, wahi tab khulega
    _selectedIndex = widget.initialIndex;
  }

  // Pages ki List
  final List<Widget> _pages = [
    const HomeUI(),
    CategoryFilterScreen(),
    const BasketScreen(),
    const OrderScreen(), // Index 3 (Shipping Icon)
    const ProfileScreen() // Index 4
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack pages ka state (scroll position) save rakhta hai
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: "Home"
          ),
          BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined),
              activeIcon: Icon(Icons.grid_view),
              label: "Category"
          ),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_basket_outlined),
              activeIcon: Icon(Icons.shopping_basket),
              label: "Basket"
          ),
          BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping_outlined),
              activeIcon: Icon(Icons.local_shipping),
              label: "Order"
          ),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: "Profile"
          ),
        ],
      ),
    );
  }
}