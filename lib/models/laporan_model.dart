import 'package:gobiz/models/product_model.dart';

class LaporanModel {
  final String? id;
  final String productId;
  final String branchesId;
  final int jumlahPesanan;
  final double totalHarga;
  final DateTime? createdAt;
  ProductModel? product;

  LaporanModel({
    this.id,
    required this.productId,
    required this.branchesId,
    required this.jumlahPesanan,
    required this.totalHarga,
    this.createdAt,
    this.product,
  });

  factory LaporanModel.fromJson(Map<String, dynamic> json, String id) {
    return LaporanModel(
      id: id,
      productId: json['productId'],
      branchesId: json['branchesId'],
      jumlahPesanan: (json['jumlahPesanan'] as num).toInt(),
      totalHarga: (json['totalHarga'] as num).toDouble(),
      createdAt:
          json['\$createdAt'] != null ? DateTime.parse(json['\$createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'branchesId': branchesId,
      'jumlahPesanan': jumlahPesanan,
      'totalHarga': totalHarga,
    };
  }
}
