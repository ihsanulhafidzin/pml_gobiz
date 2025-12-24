class ProductModel {
  final String? id;
  final String productName;
  final String? productDescription;
  final double price;
  final int stockQuantity;
  final String category;
  final String? imageUrl;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ProductModel({
    this.id,
    required this.productName,
    this.productDescription,
    required this.price,
    required this.stockQuantity,
    required this.category,
    this.imageUrl,
    required this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json, String id) {
    return ProductModel(
      id: id,
      productName: json['productName'],
      productDescription: json['productDescription'],
      price: (json['price'] as num).toDouble(),
      stockQuantity: (json['stockQuantity'] as num).toInt(),
      category: json['category'],
      imageUrl: json['imageUrl'],
      createdBy: json['createdBy'],
      createdAt:
          json['\$createdAt'] != null ? DateTime.parse(json['\$createdAt']) : null,
      updatedAt:
          json['\$updatedAt'] != null ? DateTime.parse(json['\$updatedAt']) : null,
    );
  }

  Null get description => null;

  Map<String, dynamic> toJson() {
    return {
      'productName': productName,
      'productDescription': productDescription,
      'price': price,
      'stockQuantity': stockQuantity,
      'category': category,
      'imageUrl': imageUrl,
      'createdBy': createdBy,
    };
  }
}