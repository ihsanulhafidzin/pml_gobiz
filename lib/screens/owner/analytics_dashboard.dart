import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

/// ================= ENUM =================
enum AnalyticsRange { daily, monthly, yearly }

/// ================= SAFE INT =================
int safeInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

/// ================= PAGE =================
class AnalyticsDashboard extends StatefulWidget {
  const AnalyticsDashboard({super.key});

  @override
  State<AnalyticsDashboard> createState() => _AnalyticsDashboardState();
}

class _AnalyticsDashboardState extends State<AnalyticsDashboard> {
  /// 🔧 APPWRITE CLIENT
  final Client client = Client()
    ..setEndpoint('https://cloud.appwrite.io/v1')
    ..setProject('6926d132003ba97c7266');

  static const String databaseId = '6926d144001b19890cfe';
  static const String trxCollectionId = '693b0d2e00387cdbe12e';

  late Future<_AnalyticsData> _future;
  AnalyticsRange _range = AnalyticsRange.monthly;

  @override
  void initState() {
    super.initState();
    _future = _loadAnalytics();
  }

  void _reload(AnalyticsRange r) {
    setState(() {
      _range = r;
      _future = _loadAnalytics();
    });
  }

  /// ================= LOAD ANALYTICS =================
  Future<_AnalyticsData> _loadAnalytics() async {
    final db = Databases(client);

    final res = await db.listDocuments(
      databaseId: databaseId,
      collectionId: trxCollectionId,
      queries: [
        Query.orderAsc('\$createdAt'),
        Query.limit(2000),
      ],
    );

    /// branch -> date -> total
    final Map<String, Map<String, int>> raw = {};

    for (final d in res.documents) {
      final created = DateTime.parse(d.$createdAt).toLocal();
      final total = safeInt(d.data['total']);

      /// 🔥 FIX MANY TO ONE BRANCH
      final branchRaw = d.data['branches'];
      String branchName = 'UNKNOWN';

      if (branchRaw is Map) {
        branchName =
            branchRaw['name']?.toString() ??
            branchRaw['\$id']?.toString() ??
            'UNKNOWN';
      } else if (branchRaw is String) {
        branchName = branchRaw;
      }

      late String dateKey;
      switch (_range) {
        case AnalyticsRange.daily:
          dateKey = DateFormat('yyyy-MM-dd').format(created);
          break;
        case AnalyticsRange.monthly:
          dateKey = DateFormat('yyyy-MM').format(created);
          break;
        case AnalyticsRange.yearly:
          dateKey = DateFormat('yyyy').format(created);
          break;
      }

      raw.putIfAbsent(branchName, () => {});
      raw[branchName]![dateKey] =
          (raw[branchName]![dateKey] ?? 0) + total;
    }

    /// ALL LABELS
    final labels = raw.values
        .expand((e) => e.keys)
        .toSet()
        .toList()
      ..sort();

    /// branch -> totals
    final Map<String, List<int>> branchTotals = {};
    raw.forEach((branch, data) {
      branchTotals[branch] =
          labels.map((l) => data[l] ?? 0).toList();
    });

    return _AnalyticsData(
      labels: labels,
      branchTotals: branchTotals,
    );
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Analytics Transaksi Cabang'),
        backgroundColor: const Color(0xFF1E1E2E),
      ),
      body: Column(
        children: [
          _rangeSelector(),
          Expanded(
            child: FutureBuilder<_AnalyticsData>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snap.hasError) {
                  return Center(
                    child: Text(
                      snap.error.toString(),
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                final data = snap.data!;
                if (data.labels.isEmpty || data.branchTotals.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada data transaksi',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _legend(data),
                      const SizedBox(height: 12),
                      Expanded(child: _barChart(data)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// ================= RANGE SELECTOR =================
  Widget _rangeSelector() {
    Widget btn(String text, AnalyticsRange r) {
      final active = _range == r;
      return Expanded(
        child: GestureDetector(
          onTap: () => _reload(r),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: active ? Colors.blueAccent : Colors.grey[800],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  color: active ? Colors.white : Colors.white70,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          btn('Harian', AnalyticsRange.daily),
          const SizedBox(width: 8),
          btn('Bulanan', AnalyticsRange.monthly),
          const SizedBox(width: 8),
          btn('Tahunan', AnalyticsRange.yearly),
        ],
      ),
    );
  }

  /// ================= LEGEND =================
  Widget _legend(_AnalyticsData data) {
    final colors = _colors;
    int i = 0;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: data.branchTotals.keys.map((b) {
        final c = colors[i % colors.length];
        i++;
        return Chip(
          backgroundColor: c.withOpacity(0.8),
          label: Text(b, style: const TextStyle(color: Colors.white)),
        );
      }).toList(),
    );
  }

  /// ================= GROUPED BAR CHART =================
  Widget _barChart(_AnalyticsData data) {
    final branchNames = data.branchTotals.keys.toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: _maxY(data) * 1.2,
        barTouchData: BarTouchData(enabled: true),
        gridData: FlGridData(show: true),
        borderData: FlBorderData(show: false),

        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, _) {
                final i = value.toInt();
                if (i < 0 || i >= data.labels.length) {
                  return const SizedBox.shrink();
                }
                return Text(
                  data.labels[i],
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),

        barGroups: List.generate(data.labels.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: List.generate(branchNames.length, (j) {
              final branch = branchNames[j];
              final value = data.branchTotals[branch]![i];

              return BarChartRodData(
                toY: value.toDouble(),
                width: 10,
                color: _colors[j % _colors.length],
                borderRadius: BorderRadius.circular(4),
              );
            }),
          );
        }),
      ),
    );
  }
}

/// ================= HELPERS =================
double _maxY(_AnalyticsData data) {
  double max = 0;
  for (final list in data.branchTotals.values) {
    for (final v in list) {
      if (v > max) max = v.toDouble();
    }
  }
  return max == 0 ? 10 : max;
}

const List<Color> _colors = [
  Colors.blue,
  Colors.green,
  Colors.orange,
  Colors.red,
  Colors.purple,
  Colors.teal,
  Colors.yellow,
];

/// ================= MODEL =================
class _AnalyticsData {
  final List<String> labels;
  final Map<String, List<int>> branchTotals;

  _AnalyticsData({
    required this.labels,
    required this.branchTotals,
  });
}
