class ProductModel {
  final String id;
  final String name;
  final int price;
  final String discount;
  final String image;
  final String description;
  final int quantity;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.discount,
    required this.image,
    required this.description,
    required this.quantity,
  });

  ProductModel copyWith({
    String? id,
    String? name,
    int? price,
    String? discount,
    String? image,
    String? description,
    int? quantity,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      discount: discount ?? this.discount,
      image: image ?? this.image,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductModel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}