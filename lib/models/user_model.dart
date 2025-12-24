class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? companyId;
  final String? branchId;
  final String? companyName;
  final String? branchName;
  final String? photoUrl;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.companyId,
    this.branchId,
    this.companyName,
    this.branchName,
    this.photoUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, String id) {
    String? companyId;
    String? companyName;
    if (json['companyId'] is Map<String, dynamic>) {
      companyId = json['companyId']['\$id'];
      companyName = json['companyId']['companyName'];
    } else if (json['companyId'] is String) {
      companyId = json['companyId'];
    }
    
    String? branchId;
    String? branchName;
    if (json['branchId'] is Map<String, dynamic>) {
      branchId = json['branchId']['\$id'];
      branchName = json['branchId']['name']; // Corrected from 'branchName' to 'name'
    } else if (json['branchId'] is String) {
      branchId = json['branchId'];
    }

    return UserModel(
      id: id,
      name: json['name'],
      email: json['email'],
      role: json['role'],
      companyId: companyId,
      branchId: branchId,
      companyName: companyName,
      branchName: branchName,
      photoUrl: json['photoUrl'],
    );
  }
}