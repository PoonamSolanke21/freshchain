class ProductModel {
  final String id;
  final String name;
  final String image;
  final String description;
  final int price;
  final int oldprice;
  final String category;
  final List<String> weight;
  final String discount;

  ProductModel({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
    required this.price,
    required this.oldprice,
    required this.category,
    required this.weight,
    required this.discount,
  });

  factory ProductModel.fromMap(Map<String, dynamic> data) {
    return ProductModel(
      id: data['id']?.toString() ?? '',
      name: data['name']?.toString() ?? 'No Name',
      image: data['image']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      category: data['category']?.toString() ?? '',
      discount: data['discount']?.toString() ?? '0',
      price: int.tryParse(data['price']?.toString() ?? '0') ?? 0,
      oldprice: int.tryParse(data['oldprice']?.toString() ?? '0') ?? 0,
      weight: data['weight'] != null
          ? List<String>.from(data['weight'])
          : ["500g"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'description': description,
      'price': price,
      'oldprice': oldprice,
      'category': category,
      'weight': weight,
      'discount': discount,
    };
  }
}