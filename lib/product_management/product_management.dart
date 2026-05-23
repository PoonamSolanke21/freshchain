import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductManagementPanel extends StatefulWidget {
  const ProductManagementPanel({super.key});

  @override
  State<ProductManagementPanel> createState() =>
      _ProductManagementPanelState();
}

class _ProductManagementPanelState extends State<ProductManagementPanel> {
  final Color primaryGreen = const Color(0xFF2E7D32);
  final Color bgLight = const Color(0xFFF4F7FA);

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        title: const Text(
          "Product Management",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
      ),

      /// 🔹 FIRESTORE STREAM
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore.collection("products").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No Products Available"));
          }

          var products = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: products.length,
            itemBuilder: (context, index) {
              var doc = products[index];
              var data = doc.data() as Map<String, dynamic>;

              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: SizedBox(
                    width: 50,
                    height: 50,
                    child: _displayImage(data['image'] ?? ""),
                  ),

                  /// PRODUCT NAME
                  title: Text(
                    data['name'] ?? "No Name",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  /// PRICE + STOCK
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Price : ₹${data['price']}"),
                      Text("Stock : ${data['stock_count'] ?? 0}"),
                    ],
                  ),

                  /// EDIT + DELETE
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editProduct(doc)),
                      IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => doc.reference.delete()),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      /// ADD PRODUCT BUTTON
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryGreen,
        child: const Icon(Icons.add),
        onPressed: () => _addNewProductSheet(),
      ),
    );
  }

  /// IMAGE DISPLAY
  Widget _displayImage(String imgStr) {
    if (imgStr.isEmpty) return const Icon(Icons.image);

    try {
      return Image.memory(
        base64Decode(imgStr),
        fit: BoxFit.cover,
      );
    } catch (e) {
      return Image.network(
        imgStr,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => const Icon(Icons.broken_image),
      );
    }
  }

  /// ADD PRODUCT
  void _addNewProductSheet() {
    TextEditingController nameController = TextEditingController();
    TextEditingController priceController = TextEditingController();
    TextEditingController stockController = TextEditingController();
    TextEditingController imageController = TextEditingController();

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Add Product",
                    style:
                    TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

                const SizedBox(height: 15),

                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Product Name"),
                ),

                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: "Price"),
                  keyboardType: TextInputType.number,
                ),

                TextField(
                  controller: stockController,
                  decoration: const InputDecoration(labelText: "Stock"),
                  keyboardType: TextInputType.number,
                ),

                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(labelText: "Image URL"),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                    onPressed: () async {
                      await firestore.collection("products").add({
                        "name": nameController.text,
                        "price": int.tryParse(priceController.text) ?? 0,
                        "stock_count":
                        int.tryParse(stockController.text) ?? 0,
                        "image": imageController.text,
                        "timestamp": FieldValue.serverTimestamp(),
                      });

                      Navigator.pop(context);
                    },
                    child: const Text("Save Product"))
              ],
            ),
          );
        });
  }

  /// EDIT PRODUCT
  void _editProduct(DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic>;

    TextEditingController priceController =
    TextEditingController(text: data['price'].toString());

    TextEditingController stockController =
    TextEditingController(text: (data['stock_count'] ?? 0).toString());

    showModalBottomSheet(
        context: context,
        builder: (context) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Update Product",
                    style:
                    TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

                const SizedBox(height: 20),

                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: "Price"),
                  keyboardType: TextInputType.number,
                ),

                TextField(
                  controller: stockController,
                  decoration: const InputDecoration(labelText: "Stock"),
                  keyboardType: TextInputType.number,
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                    onPressed: () async {
                      await doc.reference.update({
                        "price": int.tryParse(priceController.text) ?? 0,
                        "stock_count":
                        int.tryParse(stockController.text) ?? 0,
                      });

                      Navigator.pop(context);
                    },
                    child: const Text("Update"))
              ],
            ),
          );
        });
  }
}