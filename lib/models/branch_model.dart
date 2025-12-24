class BranchModel {
  final String id;
  final String name;
  final String address;
  final String companyId;

  BranchModel({
    required this.id,
    required this.name,
    required this.address,
    required this.companyId,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json, String id) {
    return BranchModel(
      id: id,
      name: json['name'],
      address: json['address'],
      companyId: json['companyId'],
    );
  }
}
