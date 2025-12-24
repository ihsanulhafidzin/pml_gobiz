import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gobiz/models/category_model.dart';
import 'package:gobiz/providers/category_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gobiz/services/storage_service.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/user_provider.dart';

class AddProductPage extends ConsumerStatefulWidget {
  const AddProductPage({super.key});

  @override
  ConsumerState<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends ConsumerState<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _productNameController = TextEditingController();
  final _productDescriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockQuantityController = TextEditingController();

  CategoryModel? _selectedCategory;
  XFile? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void dispose() {
    _productNameController.dispose();
    _productDescriptionController.dispose();
    _priceController.dispose();
    _stockQuantityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() => _image = pickedFile);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Silakan pilih kategori.')));
      return;
    }
    if (_isLoading) return;

    setState(() => _isLoading = true);

    final user = ref.read(userProvider).user;
    if (user == null || user.companyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: User data tidak ditemukan.')),
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      String? imageUrl;
      if (_image != null) {
        final storageService = StorageService();
        imageUrl = await storageService.uploadImage(File(_image!.path));
      }

      final newProduct = ProductModel(
        productName: _productNameController.text,
        productDescription: _productDescriptionController.text,
        price: double.parse(_priceController.text),
        stockQuantity: int.parse(_stockQuantityController.text),
        category: _selectedCategory!.name,
        createdBy: user.id,
        imageUrl: imageUrl,
      );

      await ref
          .read(productProvider.notifier)
          .addProduct(newProduct, userId: user.id, companyId: user.companyId!);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil disimpan!')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan produk: ${e.toString().replaceAll("Exception: ", "")}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1116), // Deep navy

      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1D24),
        elevation: 0,
        title: const Text(
          "Tambah Produk Baru",
          style: TextStyle(
            color: Color(0xFF4DA3FF),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF4DA3FF)),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(
                controller: _productNameController,
                label: "Nama Produk",
                icon: Icons.fastfood,
                validator: (v) =>
                    v!.isEmpty ? "Nama produk tidak boleh kosong" : null,
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _productDescriptionController,
                label: "Deskripsi Produk",
                icon: Icons.notes,
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _priceController,
                label: "Harga",
                icon: Icons.attach_money,
                keyboard: TextInputType.number,
                validator: (v) =>
                    v!.isEmpty ? "Harga tidak boleh kosong" : null,
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _stockQuantityController,
                label: "Jumlah Stok",
                icon: Icons.inventory,
                keyboard: TextInputType.number,
                validator: (v) =>
                    v!.isEmpty ? "Jumlah stok tidak boleh kosong" : null,
              ),
              const SizedBox(height: 16),

              _buildDropdown(categories),
              const SizedBox(height: 20),

              _buildImagePicker(),
              const SizedBox(height: 30),

              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------
  // 🔹 INPUT FIELD DARK + NEON BLUE
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      keyboardType: keyboard,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF4DA3FF)),
        prefixIcon: Icon(icon, color: const Color(0xFF4DA3FF)),
        filled: true,
        fillColor: const Color(0xFF1A1D24),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(22)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: Colors.white.withAlpha(38)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFF4DA3FF), width: 2),
        ),
      ),
    );
  }

  // --------------------------------------------
  // 🔹 DROPDOWN DARK CARD
  Widget _buildDropdown(List<CategoryModel> categories) {
    return DropdownButtonFormField<CategoryModel>(
      initialValue: _selectedCategory,
      dropdownColor: const Color(0xFF1A1D24),
      iconEnabledColor: const Color(0xFF4DA3FF),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: "Kategori",
        labelStyle: const TextStyle(color: Color(0xFF4DA3FF)),
        filled: true,
        fillColor: const Color(0xFF1A1D24),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(22)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: Colors.white.withAlpha(38)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFF4DA3FF), width: 2),
        ),
      ),
      items: categories.map((c) {
        return DropdownMenuItem(
          value: c,
          child: Text(c.name, style: const TextStyle(color: Colors.white)),
        );
      }).toList(),
      onChanged: (v) => setState(() => _selectedCategory = v),
      validator: (v) => v == null ? "Kategori tidak boleh kosong" : null,
    );
  }

  // --------------------------------------------
  // 🔹 IMAGE PICKER DARK
  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1D24),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withAlpha(38)),
          ),
          child: _image != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: kIsWeb
                      ? Image.network(_image!.path, fit: BoxFit.cover)
                      : Image.file(File(_image!.path), fit: BoxFit.cover),
                )
              : const Center(
                  child: Text(
                    "Belum ada gambar",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
        ),
        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: _pickImage,
          icon: const Icon(Icons.image, color: Color(0xFF4DA3FF)),
          label: const Text(
            "Pilih Gambar Produk",
            style: TextStyle(color: Color(0xFF4DA3FF)),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFF4DA3FF)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------
  // 🔹 BUTTON NEON MODERN
  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submit,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4DA3FF),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        shadowColor: const Color(0xFF4DA3FF),
        elevation: 12,
      ),
      child: _isLoading
          ? const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.5,
            )
          : const Text(
              "Simpan Produk",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
  }
}
