class CategoryModel {
  final String? id;
  final String name;

  CategoryModel({this.id, required this.name});

  // Firestore conversion
  factory CategoryModel.fromMap(Map<String, dynamic> data, String documentId) {
    return CategoryModel(
      id: documentId,
      name: data['name'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
    };
  }
}
