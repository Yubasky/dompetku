import '../core/constants/app_constants.dart';
import '../core/utils/parsers.dart';
import '../models/monthly_summary.dart';
import '../models/transaction_model.dart';
import 'connectivity_service.dart';
import 'supabase_client.dart';

/// Repository transaksi + ringkasan/statistik
class TransactionService {
  static const String _select =
      '*, kategori(nama, nama_ikon, kode_warna), dompet(nama)';

  /// Ambil transaksi dengan filter, pencarian, dan pagination (offset-limit)
  Future<List<TransactionModel>> fetch({
    required int offset,
    int limit = AppConstants.paginationLimit,
    int? year,
    int? month,
    String? type,
    String? categoryId,
    String? search,
  }) {
    return ConnectivityService.guard<List<TransactionModel>>(() async {
      var query = supabase.from(Tables.transaksi).select(_select);

      if (year != null && month != null) {
        final start = DateTime(year, month, 1);
        final end = DateTime(year, month + 1, 0);
        query = query
            .gte('tanggal_transaksi', formatDbDate(start))
            .lte('tanggal_transaksi', formatDbDate(end));
      }
      if (type != null) query = query.eq('tipe', type);
      if (categoryId != null) query = query.eq('kategori_id', categoryId);

      final keyword = _sanitize(search);
      if (keyword.isNotEmpty) {
        // Cari di catatan ATAU nama kategori
        final cats = await supabase
            .from(Tables.kategori)
            .select('id')
            .ilike('nama', '%$keyword%');
        final ids = cats.map((e) => e['id'].toString()).toList();
        final conditions = ['catatan.ilike.%$keyword%'];
        if (ids.isNotEmpty) conditions.add('kategori_id.in.(${ids.join(',')})');
        query = query.or(conditions.join(','));
      }

      final data = await query
          .order('tanggal_transaksi', ascending: false)
          .order('dibuat_pada', ascending: false)
          .range(offset, offset + limit - 1);
      return data.map((e) => TransactionModel.fromJson(e)).toList();
    });
  }

  Future<List<TransactionModel>> fetchRecent({int limit = 5}) =>
      fetch(offset: 0, limit: limit);

  Future<void> add({
    required String walletId,
    required String categoryId,
    required String type,
    required double amount,
    required String note,
    required DateTime date,
  }) {
    return ConnectivityService.guard<void>(() async {
      await supabase.from(Tables.transaksi).insert({
        'pengguna_id': requireUserId(),
        'dompet_id': walletId,
        'kategori_id': categoryId,
        'tipe': type,
        'jumlah': amount,
        'catatan': note.isEmpty ? null : note,
        'tanggal_transaksi': formatDbDate(date),
      });
    });
  }

  Future<void> update({
    required String id,
    required String walletId,
    required String categoryId,
    required String type,
    required double amount,
    required String note,
    required DateTime date,
  }) {
    return ConnectivityService.guard<void>(() async {
      await supabase.from(Tables.transaksi).update({
        'dompet_id': walletId,
        'kategori_id': categoryId,
        'tipe': type,
        'jumlah': amount,
        'catatan': note.isEmpty ? null : note,
        'tanggal_transaksi': formatDbDate(date),
      }).eq('id', id);
    });
  }

  Future<void> delete(String id) {
    return ConnectivityService.guard<void>(() async {
      await supabase.from(Tables.transaksi).delete().eq('id', id);
    });
  }

  /// Ringkasan bulanan via RPC `ambil_ringkasan_bulanan`
  Future<MonthlySummary> monthlySummary(int year, int month) {
    return ConnectivityService.guard<MonthlySummary>(() async {
      final res = await supabase.rpc(
        'ambil_ringkasan_bulanan',
        params: {'p_tahun': year, 'p_bulan': month},
      );
      if (res is Map) {
        return MonthlySummary.fromJson(Map<String, dynamic>.from(res));
      }
      return const MonthlySummary.empty();
    });
  }

  /// Arus kas harian via RPC `ambil_arus_kas_harian`
  Future<List<DailyFlow>> dailyCashflow(int year, int month) {
    return ConnectivityService.guard<List<DailyFlow>>(() async {
      final res = await supabase.rpc(
        'ambil_arus_kas_harian',
        params: {'p_tahun': year, 'p_bulan': month},
      );
      if (res is List) {
        return res
            .whereType<Map>()
            .map((e) => DailyFlow.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return <DailyFlow>[];
    });
  }

  /// Buang karakter yang merusak sintaks filter PostgREST
  String _sanitize(String? input) {
    if (input == null) return '';
    return input.replaceAll(RegExp(r'[,()%*\\]'), ' ').trim();
  }
}
