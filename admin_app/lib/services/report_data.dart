import '../models/models.dart';
import '../utils/format.dart';

enum ReportPeriod { harian, mingguan, bulanan }

class ReportRange {
  final DateTime start;
  final DateTime end;
  final String label;
  final String fileSuffix;

  const ReportRange({
    required this.start,
    required this.end,
    required this.label,
    required this.fileSuffix,
  });
}

/// Menentukan rentang tanggal laporan berdasarkan periode dan tanggal acuan.
ReportRange rangeFor(ReportPeriod p, DateTime anchor) {
  final a = dateOnly(anchor);

  switch (p) {
    case ReportPeriod.harian:
      return ReportRange(
        start: a,
        end: a,
        label: formatDate(a),
        fileSuffix: formatApiDate(a),
      );

    case ReportPeriod.mingguan:
      // Minggu berjalan: Senin - Minggu.
      final start = DateTime(a.year, a.month, a.day - (a.weekday - 1));
      final end = DateTime(start.year, start.month, start.day + 6);
      final sameMonth = start.month == end.month && start.year == end.year;

      return ReportRange(
        start: start,
        end: end,
        label: sameMonth
            ? '${start.day} - ${formatDate(end)}'
            : '${formatDate(start)} - ${formatDate(end)}',
        fileSuffix: '${formatApiDate(start)}_sd_${formatApiDate(end)}',
      );

    case ReportPeriod.bulanan:
      final start = DateTime(a.year, a.month, 1);
      final end = DateTime(a.year, a.month + 1, 0);

      return ReportRange(
        start: start,
        end: end,
        label: '1 - ${formatDate(end)}',
        fileSuffix: '${a.year}-${a.month.toString().padLeft(2, '0')}',
      );
  }
}

class ChartBucket {
  final String label;
  final double income;
  final double expense;

  const ChartBucket({
    required this.label,
    required this.income,
    required this.expense,
  });
}

/// Judul grafik sesuai periode.
String chartTitle(ReportPeriod p) {
  switch (p) {
    case ReportPeriod.harian:
      return 'Penjualan vs pengeluaran (7 hari terakhir)';
    case ReportPeriod.mingguan:
      return 'Penjualan vs pengeluaran (4 minggu terakhir)';
    case ReportPeriod.bulanan:
      return 'Penjualan vs pengeluaran (6 bulan terakhir)';
  }
}

/// Data grafik: harian = 7 hari, mingguan = 4 minggu,
/// bulanan = 6 bulan.
List<ChartBucket> buildBuckets({
  required ReportPeriod period,
  required DateTime anchor,
  required List<Sale> sales,
  required List<Expense> expenses,
}) {
  final a = dateOnly(anchor);

  double sumS(DateTime s, DateTime e) => sales
      .where(
        (x) =>
            x.sudahDibayar && !x.tanggal.isBefore(s) && !x.tanggal.isAfter(e),
      )
      .fold(0.0, (t, x) => t + x.total);

  double sumE(DateTime s, DateTime e) => expenses
      .where((x) => !x.tanggal.isBefore(s) && !x.tanggal.isAfter(e))
      .fold(0.0, (t, x) => t + x.total);

  final result = <ChartBucket>[];

  switch (period) {
    case ReportPeriod.harian:
      for (var i = 6; i >= 0; i--) {
        final d = DateTime(a.year, a.month, a.day - i);

        result.add(
          ChartBucket(
            label: formatDateShort(d),
            income: sumS(d, d),
            expense: sumE(d, d),
          ),
        );
      }
      break;

    case ReportPeriod.mingguan:
      final thisWeekStart = DateTime(a.year, a.month, a.day - (a.weekday - 1));

      for (var i = 3; i >= 0; i--) {
        final s = DateTime(
          thisWeekStart.year,
          thisWeekStart.month,
          thisWeekStart.day - 7 * i,
        );
        final e = DateTime(s.year, s.month, s.day + 6);

        result.add(
          ChartBucket(
            label: formatDateShort(s),
            income: sumS(s, e),
            expense: sumE(s, e),
          ),
        );
      }
      break;

    case ReportPeriod.bulanan:
      for (var i = 5; i >= 0; i--) {
        final s = DateTime(a.year, a.month - i, 1);
        final e = DateTime(s.year, s.month + 1, 0);

        result.add(
          ChartBucket(
            label: formatMonthShort(s),
            income: sumS(s, e),
            expense: sumE(s, e),
          ),
        );
      }
      break;
  }

  return result;
}

class SaleRow {
  final DateTime tanggal;
  final String produk;
  final String jumlah;
  final double hargaSatuan;
  final double total;

  const SaleRow({
    required this.tanggal,
    required this.produk,
    required this.jumlah,
    required this.hargaSatuan,
    required this.total,
  });
}

class ExpenseRow {
  final DateTime tanggal;
  final String namaPengeluaran;
  final String kategori;
  final double total;

  const ExpenseRow({
    required this.tanggal,
    required this.namaPengeluaran,
    required this.kategori,
    required this.total,
  });
}

/// Seluruh isi laporan untuk satu periode.
class ReportData {
  final ReportPeriod period;
  final ReportRange range;
  final List<SaleRow> salesRows;
  final List<ExpenseRow> expenseRows;
  final double totalSales;
  final double totalExpense;
  final int totalProdukTerjual;
  final int totalTransaksi;

  const ReportData({
    required this.period,
    required this.range,
    required this.salesRows,
    required this.expenseRows,
    required this.totalSales,
    required this.totalExpense,
    required this.totalProdukTerjual,
    required this.totalTransaksi,
  });

  double get sisa => totalSales - totalExpense;

  String get judulPeriode {
    switch (period) {
      case ReportPeriod.harian:
        return 'Harian';
      case ReportPeriod.mingguan:
        return 'Mingguan';
      case ReportPeriod.bulanan:
        return 'Bulanan';
    }
  }

  factory ReportData.build({
    required ReportPeriod period,
    required DateTime anchor,
    required List<Sale> sales,
    required List<Expense> expenses,
  }) {
    final range = rangeFor(period, anchor);

    // Ambil transaksi penjualan sesuai periode.

    final s =
        sales
            .where(
              (x) =>
                  x.sudahDibayar &&
                  !x.tanggal.isBefore(range.start) &&
                  !x.tanggal.isAfter(range.end),
            )
            .toList()
          ..sort((a, b) {
            final c = a.tanggal.compareTo(b.tanggal);
            return c != 0 ? c : a.id.compareTo(b.id);
          });

    // Ambil pengeluaran sesuai periode.
    final e =
        expenses
            .where(
              (x) =>
                  !x.tanggal.isBefore(range.start) &&
                  !x.tanggal.isAfter(range.end),
            )
            .toList()
          ..sort((a, b) {
            final c = a.tanggal.compareTo(b.tanggal);
            return c != 0 ? c : a.id.compareTo(b.id);
          });

    // Rincian produk yang terjual.
    final salesRows = <SaleRow>[];

    for (final sale in s) {
      if (sale.items.isEmpty) {
        salesRows.add(
          SaleRow(
            tanggal: sale.tanggal,
            produk: '-',
            jumlah: '-',
            hargaSatuan: 0,
            total: sale.total,
          ),
        );
      } else {
        for (final item in sale.items) {
          salesRows.add(
            SaleRow(
              tanggal: sale.tanggal,
              produk: item.nama,
              jumlah: '${item.jumlah} pcs',
              hargaSatuan: item.hargaSatuan,
              total: item.subtotal,
            ),
          );
        }
      }
    }

    // Rincian pengeluaran: nama dan kategori dipisahkan.
    final expenseRows = e
        .map(
          (x) => ExpenseRow(
            tanggal: x.tanggal,
            namaPengeluaran: x.namaPengeluaran,
            kategori: x.kategori,
            total: x.total,
          ),
        )
        .toList();

    // Total jumlah produk berdasarkan detail transaksi.
    final totalProdukTerjual = s.fold<int>(
      0,
      (total, sale) =>
          total + sale.items.fold<int>(0, (sum, item) => sum + item.jumlah),
    );

    return ReportData(
      period: period,
      range: range,
      salesRows: salesRows,
      expenseRows: expenseRows,

      // Total penjualan diambil dari transaksi penjualan.
      totalSales: s.fold<double>(0, (total, sale) => total + sale.total),

      totalExpense: e.fold<double>(
        0,
        (total, expense) => total + expense.total,
      ),

      totalProdukTerjual: totalProdukTerjual,

      // Satu data Sale dihitung sebagai satu transaksi.
      totalTransaksi: s.length,
    );
  }
}
