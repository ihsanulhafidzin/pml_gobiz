import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gobiz/services/storage_service.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';

class EditProductPage extends ConsumerStatefulWidget {
  final ProductModel product;

  const EditProductPage({super.key, required this.product});

  @override
  ConsumerState<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends ConsumerState<EditProductPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _productNameController;
  late TextEditingController _productDescriptionController;
  late TextEditingController _priceController;
  late TextEditingController _stockQuantityController;
  late TextEditingController _categoryController;

  XFile? _image;
  final ImagePicker _picker = ImagePicker();
  bool _imageChanged = false;

  @override
  void initState() {
    super.initState();
    _productNameController =
        TextEditingController(text: widget.product.productName);
    _productDescriptionController =
        TextEditingController(text: widget.product.productDescription);
    _priceController =
        TextEditingController(text: widget.product.price.toString());
    _stockQuantityController =
        TextEditingController(text: widget.product.stockQuantity.toString());
    _categoryController = TextEditingController(text: widget.product.category);
    if (widget.product.imageUrl != null &&
        widget.product.imageUrl!.isNotEmpty) {
      _image = XFile(widget.product.imageUrl!);
    }
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _productDescriptionController.dispose();
    _priceController.dispose();
    _stockQuantityController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  bool _isLoading = false;

  Future<void> _pickImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = pickedFile;
        _imageChanged = true;
      });
    }
  }

  Future<void> _updateProduct() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    if (_isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String? imageUrl = widget.product.imageUrl;
      if (_imageChanged && _image != null) {
        final storageService = StorageService();
        imageUrl = await storageService.uploadImage(File(_image!.path));
      }

      final updatedProduct = ProductModel(
        id: widget.product.id,
        productName: _productNameController.text,
        productDescription: _productDescriptionController.text,
        price: double.parse(_priceController.text),
        stockQuantity: int.parse(_stockQuantityController.text),
        category: _categoryController.text,
        imageUrl: imageUrl,
        createdBy: widget.product.createdBy,
      );

      await ref.read(productProvider.notifier).updateProduct(updatedProduct);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil diperbarui!')),
      );
      Navigator.of(context).pop(); // Go back to the detail page
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui produk: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Produk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextFormField(
                controller: _productNameController,
                labelText: 'Nama Produk',
                validator: (value) =>
                    value!.isEmpty ? 'Nama produk tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _productDescriptionController,
                labelText: 'Deskripsi Produk',
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _priceController,
                labelText: 'Harga',
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? 'Harga tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _stockQuantityController,
                labelText: 'Jumlah Stok',
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? 'Jumlah stok tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _categoryController,
                labelText: 'Kategori',
                validator: (value) =>
                    value!.isEmpty ? 'Kategori tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20),
              if (_image != null) ...[
                _imageChanged
                    ? (kIsWeb
                        ? Image.network(_image!.path,
                            height: 150, fit: BoxFit.cover)
                        : Image.file(File(_image!.path),
                            height: 150, fit: BoxFit.cover))
                    : Image.network(widget.product.imageUrl!,
                        height: 150, fit: BoxFit.cover),
                const SizedBox(height: 10),
              ] else ...[
                const Text('No image selected.'),
                const SizedBox(height: 10),
              ],
              ElevatedButton(
                onPressed: _pickImage,
                child: const Text('Ubah Gambar'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _updateProduct,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Simpan Perubahan'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      keyboardType: keyboardType,
      validator: validator,
    );
  }
}