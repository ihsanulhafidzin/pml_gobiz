import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:gobiz/screens/cabang/cabang_dashboard.dart';
import '../../providers/cart_provider.dart';
import '../../services/appwrite_service.dart';
import 'qris_page.dart';

class PaymentInvoicePage extends ConsumerStatefulWidget {
  const PaymentInvoicePage({super.key});

  @override
  ConsumerState<PaymentInvoicePage> createState() =>
      _PaymentInvoicePageState();
}

class _PaymentInvoicePageState extends ConsumerState<PaymentInvoicePage> {
  bool loading = false;
  final uuid = const Uuid();

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF0F1116);
    const card = Color(0xFF1A1D24);
    const primary = Color(0xFF4DA3FF);
    const cash = Color(0xFF4CAF50);
    const text = Color(0xFFEDEDED);

    final cart = ref.watch(cartProvider);
    final totalItems =
        cart.items.fold<int>(0, (s, i) => s + i.quantity);
    final totalPrice = cart.totalPrice;

    final date =
        DateFormat("dd MMMM yyyy, HH:mm").format(DateTime.now());

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: card,
        title:
            const Text("Invoice Pembayaran", style: TextStyle(color: text)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Tanggal Transaksi",
                style: TextStyle(color: Colors.grey[400])),
            const SizedBox(height: 4),
            Text(date,
                style: const TextStyle(
                    color: text, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Text("Ringkasan Pesanan",
                style: TextStyle(
                    color: text,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: cart.items.length,
                itemBuilder: (_, i) {
                  final item = cart.items[i];
                  return Card(
                    color: card,
                    child: ListTile(
                      title: Text(item.product.productName,
                          style: const TextStyle(color: text)),
                      subtitle: Text(
                        "${item.quantity} x Rp ${item.product.price}",
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                      trailing: Text(
                        "Rp ${item.quantity * item.product.price}",
                        style: const TextStyle(
                            color: primary,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _row("Total Barang", "$totalItems item"),
                  const SizedBox(height: 8),
                  _row("Total Harga", "Rp $totalPrice"),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: loading ? null : _payWithQRIS,
                icon: const Icon(Icons.qr_code),
                label: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Text("Bayar dengan QRIS"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () =>
                    _openCashDialog(context, totalPrice),
                icon: const Icon(Icons.money),
                label: const Text("Bayar Tunai"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cash,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= QRIS =================
  Future<void> _payWithQRIS() async {
    if (loading) return;
    setState(() => loading = true);

    try {
      final cart = ref.read(cartProvider);
      final service = AppwriteService();

      final cashierDocId =
          await service.getCurrentCashierId();
      final branchId =
          await service.getCurrentUserBranchId();

      if (cashierDocId == null || branchId == null) {
        _snack("Data user / cabang tidak valid");
        return;
      }

      final invoiceNumber = "INV-QRIS-${uuid.v4()}";

      final res = await service.createExecution(
        functionId: "69420e1900132aeab0fa",
        body: {
          "invoice_number": invoiceNumber,
          "subtotal": cart.totalPrice.toInt(),
          "total": cart.totalPrice.toInt(),
          "payment_method": "qris",
          "payment_status": "pending",
          "branch": branchId,
          "cashier_id": cashierDocId,
          "owner_id": cashierDocId,
          "items": cart.items.map((i) {
            return {
              "product_id": i.product.id,
              "name": i.product.productName,
              "qty": i.quantity,
              "price": i.product.price,
            };
          }).toList(),
        },
      );

      if (res['success'] != true) {
        _snack(res['message'] ?? "Gagal membuat QRIS");
        return;
      }

      final String? qrUrl = res['qr_url'];
      if (qrUrl == null) {
        _snack("QRIS tidak diterima dari server");
        return;
      }

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QrisPage(
            qrUrl: qrUrl,
            amount: cart.totalPrice.toInt(),
          ),
        ),
      );
    } catch (e) {
      _snack("Error: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  // ================= CASH =================
  Future<void> _payWithCash(double total) async {
    if (loading) return;
    setState(() => loading = true);

    try {
      final cart = ref.read(cartProvider);
      final service = AppwriteService();

      final cashierDocId =
          await service.getCurrentCashierId();
      final branchId =
          await service.getCurrentUserBranchId();

      if (cashierDocId == null || branchId == null) {
        _snack("Data user / cabang tidak valid");
        return;
      }

      final invoiceNumber = "INV-CASH-${uuid.v4()}";

      final res = await service.createExecution(
        functionId: "69420e1900132aeab0fa",
        body: {
          "invoice_number": invoiceNumber,
          "subtotal": total.toInt(),
          "total": total.toInt(),
          "payment_method": "cash",
          "payment_status": "paid",
          "notes": "Pembayaran tunai",
          "branch": branchId,
          "cashier_id": cashierDocId,
          "owner_id": cashierDocId,
          "items": cart.items.map((i) {
            return {
              "product_id": i.product.id,
              "name": i.product.productName,
              "qty": i.quantity,
              "price": i.product.price,
            };
          }).toList(),
        },
      );

      if (res['success'] != true) {
        _snack(res['message'] ?? "Pembayaran CASH gagal");
        return;
      }

      ref.read(cartProvider.notifier).clearCart();

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
            builder: (_) => const PaymentSuccessPage()),
        (_) => false,
      );
    } catch (e) {
      _snack("Error: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  void _openCashDialog(BuildContext context, double total) {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Pembayaran Tunai"),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration:
              const InputDecoration(hintText: "Masukkan jumlah uang"),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal")),
          TextButton(
            onPressed: () {
              final input = double.tryParse(c.text) ?? 0;
              if (input < total) {
                _snack("Uang kurang");
              } else {
                Navigator.pop(context);
                _payWithCash(total);
              }
            },
            child: const Text("Proses"),
          ),
        ],
      ),
    );
  }

  Widget _row(String l, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(l, style: const TextStyle(color: Colors.white70)),
        Text(v,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(m)));
  }
}

// ================= PAYMENT SUCCESS PAGE =================
class PaymentSuccessPage extends StatelessWidget {
  const PaymentSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1116),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 100,
            ),
            const SizedBox(height: 24),
            const Text(
              "Pembayaran Berhasil",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
          ElevatedButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => CabangDashboard(),
              ),
              (route) => false,
            );
          },
          child: const Text("Kembali ke Menu"),
        ),

          ],
        ),
      ),
    );
  }
}
