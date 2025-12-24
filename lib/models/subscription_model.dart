class SubscriptionModel {
  final String id;
  final String name;
  final int price;
  final int duration;
  final int maxTenant;
  final String description;
  final bool isActive;
  final String createdAt;

  SubscriptionModel({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
    required this.maxTenant,
    required this.description,
    required this.isActive,
    required this.createdAt,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['\$id'],
      name: json['name'],
      price: json['price'],
      duration: json['duration'],
      maxTenant: json['maxTenant'],
      description: json['description'],
      isActive: json['isActive'],
      createdAt: json['\$createdAt'],
    );
  }
}
