import 'package:flutter/material.dart';
import 'package:appwrite/models.dart' as models;
import '../../config/appwrite_client.dart';

class EditSubscriptionScreen extends StatefulWidget {
  final models.Document subscription;

  const EditSubscriptionScreen({super.key, required this.subscription});

  @override
  State<EditSubscriptionScreen> createState() => _EditSubscriptionScreenState();
}

class _EditSubscriptionScreenState extends State<EditSubscriptionScreen> {
  late final TextEditingController nameController;
  late final TextEditingController priceController;
  late final TextEditingController durationController;
  late final TextEditingController maxTenantController;
  late final TextEditingController descriptionController;

  final _formKey = GlobalKey<FormState>();
  bool loading = false;

  @override
  void initState() {
    super.initState();
    final data = widget.subscription.data;
    nameController = TextEditingController(
      text: data['name']?.toString() ?? '',
    );
    priceController = TextEditingController(
      text: data['price']?.toString() ?? '',
    );
    durationController = TextEditingController(
      text: data['duration']?.toString() ?? '',
    );
    maxTenantController = TextEditingController(
      text: data['maxTenant']?.toString() ?? '',
    );
    descriptionController = TextEditingController(
      text: data['description']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    durationController.dispose();
    maxTenantController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _updateSubscription() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    int parseInt(String v) {
      try {
        return int.parse(v);
      } catch (_) {
        return 0;
      }
    }

    final Map<String, dynamic> updatedData = {
      'name': nameController.text.trim(),
      'price': parseInt(priceController.text.trim()),
      'duration': parseInt(durationController.text.trim()),
      'maxTenant': parseInt(maxTenantController.text.trim()),
      'description': descriptionController.text.trim(),
    };

    try {
      await AppwriteClientConfig.database.updateDocument(
        databaseId: '6926d144001b19890cfe', // ganti jika perlu
        collectionId: '6938f22d00129b74b343', // ganti jika perlu
        documentId: widget.subscription.$id,
        data: updatedData,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paket langganan berhasil diperbarui')),
      );
      Navigator.pop(context, true); // return true agar list direfresh
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memperbarui: $e')));
      setState(() => loading = false);
    }
  }

  Future<void> _confirmAndDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Paket'),
        content: const Text('Yakin ingin menghapus paket ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => loading = true);
    try {
      await AppwriteClientConfig.database.deleteDocument(
        databaseId: '6926d144001b19890cfe', // ganti jika perlu
        collectionId: '6938f22d00129b74b343', // ganti jika perlu
        documentId: widget.subscription.$id,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paket langganan berhasil dihapus')),
      );
      Navigator.pop(context, true); // inform previous screen to refresh
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Paket Langganan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: loading ? null : _confirmAndDelete,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Paket',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: priceController,
                decoration: const InputDecoration(
                  labelText: 'Harga (Rp)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Harga wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: durationController,
                decoration: const InputDecoration(
                  labelText: 'Durasi (hari)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Durasi wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: maxTenantController,
                decoration: const InputDecoration(
                  labelText: 'Max Tenant',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Max tenant wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: loading ? null : _updateSubscription,
                  child: loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Simpan Perubahan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
