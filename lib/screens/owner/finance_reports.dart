import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';

class FinanceReports extends StatefulWidget {
  const FinanceReports({super.key});

  @override
  State<FinanceReports> createState() => _FinanceReportsState();
}

class _FinanceReportsState extends State<FinanceReports> {
  // ================= CLIENT =================
  final Client client = Client()
    ..setEndpoint('https://cloud.appwrite.io/v1')
    ..setProject('6926d132003ba97c7266');

  static const String databaseId = '6926d144001b19890cfe';
  static const String trxCollectionId = '693b0d2e00387cdbe12e';
  static const String branchCollectionId = 'ISI_DENGAN_BRANCH_COLLECTION_ID';

  final Map<String, String> _branchCache = {};
  final Map<String, List<Map<String, dynamic>>> _trxByBranch = {};

  String? _selectedBranchId;
  Future<void>? _initFuture;

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    _initFuture = _loadAll();
  }

  // ================= LOAD DATA =================
  Future<void> _loadAll() async {
    final db = Databases(client);

    final res = await db.listDocuments(
      databaseId: databaseId,
      collectionId: trxCollectionId,
      queries: [Query.orderDesc('\$createdAt')],
    );

    for (final d in res.documents) {
      final branch = d.data['branches'];
      if (branch == null || branch is! Map) continue;

      final branchId = branch['\$id'];
      final branchName = branch['name'];

      _branchCache[branchId] = branchName;

      _trxByBranch.putIfAbsent(branchId, () => []);

      _trxByBranch[branchId]!.add({
        'invoice': d.data['invoice_number'] ?? '-',
        'total': d.data['total'] ?? 0,
        'items': d.data['items'] ?? [],
        'cashier': d.data['cashier_id'],
        'branchName': branchName,
      });
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
        backgroundColor: const Color(0xFF1E1E2E),
      ),
      body: FutureBuilder(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildBranchGrid(),
                const SizedBox(height: 16),
                _buildSummary(),
                const SizedBox(height: 16),
                Expanded(child: _buildTransactions()),
              ],
            ),
          );
        },
      ),
    );
  }

  // ================= BRANCH GRID =================
  Widget _buildBranchGrid() {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.8,
      children: [
        _branchTile(
          title: 'Semua Cabang',
          selected: _selectedBranchId == null,
          onTap: () => setState(() => _selectedBranchId = null),
        ),
        ..._branchCache.entries.map(
          (e) => _branchTile(
            title: e.value,
            selected: _selectedBranchId == e.key,
            onTap: () => setState(() => _selectedBranchId = e.key),
          ),
        ),
      ],
    );
  }

  Widget _branchTile({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.blueAccent : const Color(0xFF252525),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ================= SUMMARY =================
  Widget _buildSummary() {
    final list = _getFilteredTransactions();
    final total = list.fold<int>(0, (s, e) => s + (e['total'] as int));

    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        'Total Omzet: ${_rupiah(total)}',
        style: const TextStyle(
          color: Colors.green,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ================= TRANSACTIONS =================
  Widget _buildTransactions() {
    final trx = _getFilteredTransactions();

    if (trx.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada transaksi',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    return ListView.builder(
      itemCount: trx.length,
      itemBuilder: (_, i) => _TransactionItem(trx: trx[i]),
    );
  }

  List<Map<String, dynamic>> _getFilteredTransactions() {
    if (_selectedBranchId == null) {
      return _trxByBranch.values.expand((e) => e).toList();
    }
    return _trxByBranch[_selectedBranchId] ?? [];
  }
}

// ================= TRANSACTION ITEM =================
class _TransactionItem extends StatelessWidget {
  final Map<String, dynamic> trx;

  const _TransactionItem({required this.trx});

  @override
  Widget build(BuildContext context) {
    final items = trx['items'] as List;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF252525),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            trx['invoice'],
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Cabang: ${trx['branchName']}',
            style: const TextStyle(color: Colors.blueAccent, fontSize: 12),
          ),
          const Divider(color: Colors.white24),
          ...items.map(
            (i) => Text(
              '• ${i['name']} x${i['qty']} = ${_rupiah(i['price'] * i['qty'])}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              _rupiah(trx['total']),
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= FORMAT RUPIAH =================
String _rupiah(int value) {
  return 'Rp ${value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => '.',
  )}';
}
