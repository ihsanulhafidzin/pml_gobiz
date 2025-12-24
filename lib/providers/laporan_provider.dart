import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gobiz/models/laporan_model.dart';
import '../services/laporan_service.dart';

final laporanServiceProvider = Provider<LaporanService>((ref) {
  return LaporanService();
});

final laporanProvider =
    FutureProvider.family<List<LaporanModel>, String>((ref, branchId) async {
  final laporanService = ref.read(laporanServiceProvider);
  return laporanService.getLaporanByBranch(branchId);
});
