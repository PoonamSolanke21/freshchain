import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class AdminStockModule extends StatefulWidget {
  const AdminStockModule({super.key});

  @override
  State<AdminStockModule> createState() => _AdminStockModuleState();
}

class _AdminStockModuleState extends State<AdminStockModule> {
  final Color primaryBlue = const Color(0xFF1A3B8E);
  final Color secondaryBlue = const Color(0xFF283593);
  final Color bgLight = const Color(0xFFF8FAFF);
  final List<String> categories = ["Fruit", "Vegetable", "Other"];

  Widget _renderImage(String imgSource) {
    if (imgSource.isEmpty) return Icon(Icons.image_outlined, color: primaryBlue, size: 30);
    if (imgSource.startsWith('http')) {
      return Image.network(imgSource, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image));
    }
    try {
      return Image.memory(base64Decode(imgSource), fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image));
    } catch (e) {
      return const Icon(Icons.broken_image, color: Colors.orange);
    }
  }

  void _showProductSheet({DocumentSnapshot? existingDoc}) {
    final nameCtrl = TextEditingController();
    final salePriceCtrl = TextEditingController();
    final mrpPriceCtrl = TextEditingController();
    final discountCtrl = TextEditingController();
    final stockCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = "Fruit";
    String imageString = "";
    File? displayFile;

    if (existingDoc != null) {
      var data = existingDoc.data() as Map<String, dynamic>;
      nameCtrl.text = data['name'] ?? "";
      salePriceCtrl.text = data['price']?.toString() ?? "";
      mrpPriceCtrl.text = data['mrp']?.toString() ?? "";
      discountCtrl.text = data['discount']?.toString() ?? "";
      stockCtrl.text = (data['stock_count'] ?? 0).toString();
      descCtrl.text = data['description'] ?? "";
      imageString = data['image'] ?? "";
      category = data['category'] ?? "Fruit";
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 15),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                const SizedBox(height: 20),
                Text(existingDoc == null ? "Add New Stock" : "Edit Product Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryBlue)),
                const SizedBox(height: 20),

                GestureDetector(
                  onTap: () async {
                    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 40);
                    if (picked != null) {
                      File file = File(picked.path);
                      setModalState(() { displayFile = file; imageString = base64Encode(file.readAsBytesSync()); });
                    }
                  },
                  child: Container(
                    height: 100, width: 100,
                    decoration: BoxDecoration(color: const Color(0xFFFFF9E7), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.orange.shade100)),
                    child: ClipRRect(borderRadius: BorderRadius.circular(20), child: displayFile != null ? Image.file(displayFile!, fit: BoxFit.cover) : _renderImage(imageString)),
                  ),
                ),
                const SizedBox(height: 25),

                _inputField(Icons.category, "Category", isDropdown: true,
                    dropdownWidget: DropdownButton<String>(
                      value: category, isExpanded: true, underline: Container(),
                      items: categories.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setModalState(() => category = v!),
                    )),
                _inputField(Icons.inventory_2_outlined, "Product Name", controller: nameCtrl),
                Row(children: [
                  Expanded(child: _inputField(Icons.payments_outlined, "Sale Price", controller: salePriceCtrl, kbType: TextInputType.number)),
                  const SizedBox(width: 10),
                  Expanded(child: _inputField(Icons.history_toggle_off, "MRP Price", controller: mrpPriceCtrl, kbType: TextInputType.number)),
                ]),
                Row(children: [
                  Expanded(child: _inputField(Icons.percent, "Discount", controller: discountCtrl, kbType: TextInputType.number)),
                  const SizedBox(width: 10),
                  Expanded(child: _inputField(Icons.scale_outlined, "Stock (kg)", controller: stockCtrl, kbType: TextInputType.number)),
                ]),
                _inputField(Icons.description_outlined, "Product Description", controller: descCtrl, maxLines: 3),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: secondaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                    onPressed: () async {
                      if (nameCtrl.text.isEmpty) return;
                      final data = {
                        "name": nameCtrl.text, "price": int.tryParse(salePriceCtrl.text) ?? 0,
                        "mrp": int.tryParse(mrpPriceCtrl.text) ?? 0, "discount": int.tryParse(discountCtrl.text) ?? 0,
                        "stock_count": int.tryParse(stockCtrl.text) ?? 0, "description": descCtrl.text,
                        "image": imageString, "category": category, "timestamp": FieldValue.serverTimestamp()
                      };
                      if (existingDoc == null) { await FirebaseFirestore.instance.collection("products").add(data); }
                      else { await existingDoc.reference.update(data); }
                      Navigator.pop(sheetContext);
                    },
                    child: Text(existingDoc == null ? "ADD PRODUCT" : "UPDATE PRODUCT", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 30)
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField(IconData icon, String label, {TextEditingController? controller, bool isDropdown = false, Widget? dropdownWidget, TextInputType kbType = TextInputType.text, int maxLines = 1}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(color: const Color(0xFFF1F5FB), borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Icon(icon, color: secondaryBlue, size: 22),
          const SizedBox(width: 15),
          Expanded(child: isDropdown ? dropdownWidget! : TextField(
            controller: controller, keyboardType: kbType, maxLines: maxLines,
            decoration: InputDecoration(hintText: label, border: InputBorder.none, hintStyle: const TextStyle(fontSize: 14, color: Colors.grey)),
          )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        title: const Text("Inventory Management", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true, backgroundColor: Colors.white, elevation: 0.5, foregroundColor: primaryBlue,
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80, right: 10),
        child: FloatingActionButton.extended(
          onPressed: () => _showProductSheet(),
          backgroundColor: const Color(0xFF2E7D32),
          icon: const Icon(Icons.add_box_rounded, color: Colors.white),
          label: const Text("ADD ITEM", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("products").orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          var docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 160),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              var data = docs[i].data() as Map<String, dynamic>;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: Container(width: 60, height: 60, decoration: BoxDecoration(color: bgLight, borderRadius: BorderRadius.circular(15)), child: ClipRRect(borderRadius: BorderRadius.circular(15), child: _renderImage(data['image'] ?? ""))),
                  title: Text(data['name'] ?? "", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("₹${data['price']} | ${data['stock_count']} kg available"),
                  trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => FirebaseFirestore.instance.collection("products").doc(docs[i].id).delete()),
                  onTap: () => _showProductSheet(existingDoc: docs[i]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}