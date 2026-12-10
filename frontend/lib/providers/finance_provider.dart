import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/format.dart';

/// Menyimpan data produk, penjualan, dan pengeluaran dari server Laravel,
/// serta menyediakan perhitungan total untuk Dashboard, Riwayat, dan Laporan.
class FinanceProvider extends ChangeNotifier {
  List<Produk> _produk = [];
  List<Sale> _sales = [];
  List<Expense> _expenses = [];

  bool isLoading = false;
  String? error;

  List<Produk> get produk => List.unmodifiable(_produk);
  List<Sale> get sales => List.unmodifiable(_sales);
  List<Expense> get expenses => List.unmodifiable(_expenses);

  Future<void> loadAll() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final r = await Future.wait([
        ApiService.getProduk(),
        ApiService.getPenjualan(),
        ApiService.getPengeluaran(),
      ]);

      _produk =
          r[0]
              .whereType<Map>()
              .map((e) => Produk.fromJson(Map<String, dynamic>.from(e)))
              .toList()
            ..sort(
              (a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()),
            );

      _sales =
          r[1]
              .whereType<Map>()
              .map((e) => Sale.fromJson(Map<String, dynamic>.from(e)))
              .toList()
            ..sort((a, b) {
              final c = b.tanggal.compareTo(a.tanggal);
              return c != 0 ? c : b.id.compareTo(a.id);
            });

      _expenses =
          r[2]
              .whereType<Map>()
              .map((e) => Expense.fromJson(Map<String, dynamic>.from(e)))
              .toList()
            ..sort((a, b) {
              final c = b.tanggal.compareTo(a.tanggal);
              return c != 0 ? c : b.id.compareTo(a.id);
            });
    } catch (e) {
      error = describeError(e);
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadProduk() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final r = await ApiService.getProduk();

      _produk =
          r
              .whereType<Map>()
              .map((e) => Produk.fromJson(Map<String, dynamic>.from(e)))
              .toList()
            ..sort(
              (a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()),
            );
    } catch (e) {
      error = describeError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------
  // PERHITUNGAN
  // ---------------------------------------------------------

  List<Sale> salesInRange(DateTime start, DateTime end) => _sales
      .where((s) => !s.tanggal.isBefore(start) && !s.tanggal.isAfter(end))
      .toList();

  List<Expense> expensesInRange(DateTime start, DateTime end) => _expenses
      .where((e) => !e.tanggal.isBefore(start) && !e.tanggal.isAfter(end))
      .toList();

  double sumSales(DateTime start, DateTime end) =>
      salesInRange(start, end).fold(0.0, (s, e) => s + e.total);

  double sumExpenses(DateTime start, DateTime end) =>
      expensesInRange(start, end).fold(0.0, (s, e) => s + e.total);

  /// Gabungan penjualan + pengeluaran, terbaru di atas.
  List<Txn> get transactions {
    final list = <Txn>[
      ..._sales.map(
        (s) => Txn(
          isIncome: true,
          id: s.id,
          date: s.tanggal,
          title: s.pelanggan.isNotEmpty ? s.pelanggan : 'Penjualan',
          subtitle: s.ringkasanProduk,
          amount: s.total,
        ),
      ),
      ..._expenses.map(
        (e) => Txn(
          isIncome: false,
          id: e.id,
          date: e.tanggal,
          title: e.kategori,
          subtitle: 'Pengeluaran',
          amount: e.total,
        ),
      ),
    ];
    list.sort((a, b) {
      final c = b.date.compareTo(a.date);
      return c != 0 ? c : b.id.compareTo(a.id);
    });
    return list;
  }

  // ---------------------------------------------------------
  // PRODUK
  // ---------------------------------------------------------

  Future<void> tambahProduk(String nama, double harga) async {
    await ApiService.tambahProduk(nama, harga);
    await loadAll();
  }

  Future<void> ubahProduk(int id, String nama, double harga) async {
    await ApiService.ubahProduk(id, nama, harga);
    await loadAll();
  }

  Future<void> hapusProduk(int id) async {
    await ApiService.hapusProduk(id);
    await loadAll();
  }

  /// Mengisi 4 produk contoh (sesuai contoh laporan).
  Future<void> tambahProdukContoh() async {
    const contoh = [
      ['Dubai Chewy Cookie', 28000.0],
      ['Brownies Bite', 20000.0],
      ['Cookies', 25000.0],
      ['Kunafa Cookies', 35000.0],
    ];
    for (final c in contoh) {
      await ApiService.tambahProduk(c[0] as String, c[1] as double);
    }
    await loadAll();
  }

  // ---------------------------------------------------------
  // PENJUALAN
  // ---------------------------------------------------------

  /// Total dihitung otomatis dari produk x jumlah.
  Future<void> simpanPenjualan({
    required DateTime tanggal,
    required String pelanggan,
    required List<SaleLineInput> items,
  }) async {
    final total = items.fold<double>(0, (s, i) => s + i.subtotal);

    final id = await ApiService.tambahPenjualan(
      tanggal: formatApiDate(tanggal),
      pelanggan: pelanggan,
      total: total,
    );

    try {
      for (final it in items) {
        await ApiService.tambahDetail(
          idPenjualan: id,
          idProduk: it.produkId,
          jumlah: it.jumlah,
          hargaSatuan: it.harga,
          subtotal: it.subtotal,
        );
      }
    } catch (e) {
      // Batalkan penjualan yang setengah tersimpan agar data tetap rapi.
      try {
        await ApiService.hapusPenjualan(id);
      } catch (_) {}
      rethrow;
    }

    await loadAll();
  }

  // ---------------------------------------------------------
  // PENGELUARAN
  // ---------------------------------------------------------

  /// Tabel pengeluaran di database terhubung ke satu penjualan
  /// (id_penjualan wajib), jadi dipakai penjualan terbaru.
  int? get latestSaleId {
    if (_sales.isEmpty) return null;
    return _sales.map((s) => s.id).reduce((a, b) => a > b ? a : b);
  }

  Future<void> simpanPengeluaran({
    required DateTime tanggal,
    required String keterangan,
    required double total,
  }) async {
    final saleId = latestSaleId;
    if (saleId == null) {
      throw ApiException(
        'Catat minimal satu penjualan dulu sebelum mencatat pengeluaran.',
      );
    }

    await ApiService.tambahPengeluaran(
      idPenjualan: saleId,
      kategori: keterangan,
      tanggal: formatApiDate(tanggal),
      total: total,
    );
    await loadAll();
  }

  Future<void> hapusPengeluaran(int id) async {
    // Hapus dari daftar lebih dulu supaya swipe-to-delete tidak error.
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();

    try {
      await ApiService.hapusPengeluaran(id);
    } finally {
      await loadAll();
    }
  }
}
