import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gobiz/providers/laporan_provider.dart';
import 'package:gobiz/providers/user_provider.dart';

class LaporanPage extends ConsumerWidget {
  const LaporanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // === THEME MATCH DASHBOARD ===
    final Color backgroundColor = const Color(0xFF0F1116);
    final Color cardColor = const Color(0xFF1A1D24);
    final Color primaryColor = const Color(0xFF4DA3FF);
    final Color textColor = const Color(0xFFEDEDED);

    final userState = ref.watch(userProvider);
    final branchId = userState.user?.branchId;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
        title: Text(
          "Laporan Penjualan",
          style: TextStyle(
            fontSize: 22,
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: branchId == null
          ? Center(
              child: Text(
                'User tidak terasosiasi dengan cabang manapun.',
                style: TextStyle(color: textColor),
              ),
            )
          : ref.watch(laporanProvider(branchId)).when(
                data: (laporanList) {
                  if (laporanList.isEmpty) {
                    return Center(
                      child: Text(
                        'Belum ada laporan untuk cabang ini.',
                        style: TextStyle(color: textColor),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: laporanList.length,
                    itemBuilder: (context, index) {
                      final laporan = laporanList[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Card(
                          color: cardColor,
                          elevation: 4,
                          shadowColor: primaryColor.withAlpha(38),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  laporan.product?.productName ?? 'Produk tidak ditemukan',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Jumlah Pesanan: ${laporan.jumlahPesanan}',
                                      style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      'Total Harga: Rp ${laporan.totalHarga}',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                if (laporan.createdAt != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tanggal: ${laporan.createdAt!.toLocal().toString().substring(0, 16)}',
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 12,
                                    ),
                                  ),
                                ]
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Text(
                    'Error: $error',
                    style: TextStyle(color: textColor),
                  ),
                ),
              ),
    );
  }
}
